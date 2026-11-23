import 'package:flutter/services.dart';

import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sensor_stream_adapter.dart';
import '../domain/proximity_sample.dart';
import '../domain/proximity_service.dart';

typedef ProximityEventStreamFactory = Stream<dynamic> Function();

/// Sensor de proximidad real vía EventChannel `hardware/proximity` (solo
/// Android, Req. 7.6). El canal emite `true` o un mapa de telemetría física
/// si hay un objeto cerca. Sin implementación nativa, devuelve un
/// [UnsupportedFailure] tipado; nunca cambia a una implementación simulada
/// (Req. 7.7).
class RealProximityService implements ProximityService {
  RealProximityService({ProximityEventStreamFactory? streamFactory})
    : _factory = streamFactory ?? _defaultFactory;

  static const EventChannel channel = EventChannel('hardware/proximity');

  final ProximityEventStreamFactory _factory;

  static Stream<dynamic> _defaultFactory() => channel.receiveBroadcastStream();

  @override
  Stream<Result<bool>> watch() => adaptSensorStream<dynamic, bool>(
    source: _factory,
    map: (e) => ProximitySample.fromDynamic(e).near,
    sensorName: 'el sensor de proximidad',
  );

  @override
  Stream<Result<ProximitySample>> watchDetailed() =>
      adaptSensorStream<dynamic, ProximitySample>(
        source: _factory,
        map: ProximitySample.fromDynamic,
        sensorName: 'el sensor de proximidad',
      );
}
