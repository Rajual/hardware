import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../domain/temperature_sample.dart';
import '../domain/temperature_service.dart';
import 'temperature_channel_datasource.dart';
import 'temperature_ffi_datasource.dart';
import 'temperature_web_datasource.dart';

/// Orquestador de [TemperatureService] que separa explícitamente las 3 vías:
/// - [TemperatureFfiDataSource]: lectura síncrona C con `dart:ffi` (Linux/Windows).
/// - [TemperatureChannelDataSource]: mensajería `MethodChannel` (Android/iOS/macOS).
/// - [TemperatureWebDataSource]: W3C Compute Pressure API en navegador Web.
class RealTemperatureService implements TemperatureService {
  RealTemperatureService({
    TemperatureFfiDataSource? ffiDataSource,
    TemperatureChannelDataSource? channelDataSource,
    TemperatureWebDataSource? webDataSource,
    MethodChannel? channel,
    double? Function()? ffiReader,
  }) : _ffi = ffiDataSource ?? TemperatureFfiDataSource(reader: ffiReader),
       _channel =
           channelDataSource ?? TemperatureChannelDataSource(channel: channel),
       _web = webDataSource ?? TemperatureWebDataSource();

  final TemperatureFfiDataSource _ffi;
  final TemperatureChannelDataSource _channel;
  final TemperatureWebDataSource _web;

  @override
  Future<Result<TemperatureSample>> read() async {
    if (kIsWeb) return _web.read();

    final ffiResult = await _ffi.read();
    if (ffiResult.isRight()) return ffiResult;

    return _channel.read();
  }

  @override
  Future<Result<TemperatureSample>> readViaFfi() => _ffi.read();

  @override
  Future<Result<TemperatureSample>> readViaChannel() => _channel.read();
}
