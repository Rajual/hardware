import 'package:flutter/services.dart';

import '../../domain/failures/hardware_failure.dart';
import '../../domain/services/light_sensor_service.dart';
import 'sensor_stream_adapter.dart';

typedef LightEventStreamFactory = Stream<dynamic> Function();

/// Sensor de luz real vía EventChannel `hardware/light` (solo Android,
/// Req. 7.6). Sin implementación nativa disponible, devuelve un
/// [UnsupportedFailure] tipado; nunca cambia a una implementación simulada
/// (Req. 7.7).
class RealLightSensorService implements LightSensorService {
  RealLightSensorService({LightEventStreamFactory? streamFactory})
    : _factory = streamFactory ?? _defaultFactory;

  static const EventChannel channel = EventChannel('hardware/light');

  final LightEventStreamFactory _factory;

  static Stream<dynamic> _defaultFactory() => channel.receiveBroadcastStream();

  @override
  Stream<Result<double>> watch() => adaptSensorStream<dynamic, double>(
    source: _factory,
    map: (e) => e is num && e.isFinite ? e.toDouble() : 0,
    sensorName: 'el sensor de luz',
  );
}
