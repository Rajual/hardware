import 'dart:async';

import 'package:flutter/services.dart' show MissingPluginException;
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';

import '../domain/device_info.dart';
import '../domain/device_info_channel.dart';
import 'device_info_api.g.dart';

/// Tiempo máximo de la llamada al canal (Req. 11.2).
const Duration kDeviceInfoTimeout = Duration(seconds: 2);

/// [DeviceInfoChannel] real basado en Pigeon (Req. 11.1, 11.2, 11.13).
///
/// Sin canal nativo (`MissingPluginException`), devuelve un
/// [UnsupportedFailure] tipado; nunca sustituye los datos por valores
/// simulados.
class RealDeviceInfoChannel implements DeviceInfoChannel {
  RealDeviceInfoChannel({
    Future<DeviceInfoDto> Function()? fetch,
    this.timeout = kDeviceInfoTimeout,
  }) : _fetch = fetch ?? DeviceInfoApi().getDeviceInfo;

  final Future<DeviceInfoDto> Function() _fetch;
  final Duration timeout;

  @override
  Future<Result<DeviceInfo>> getDeviceInfo() => guard(() async {
    try {
      final dto = await _fetch().timeout(timeout);
      return DeviceInfo.fromMap({
        'model': dto.model,
        'osVersion': dto.osVersion,
        'manufacturer': dto.manufacturer,
      });
    } on MissingPluginException {
      throw const UnsupportedFailure(
        'El canal nativo de información del dispositivo no está disponible',
      );
    }
  });
}
