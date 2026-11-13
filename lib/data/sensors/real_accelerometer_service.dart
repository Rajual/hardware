import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/accel_sample.dart';
import '../../domain/entities/sampling_rate.dart';
import '../../domain/failures/hardware_failure.dart';
import '../../domain/services/accelerometer_service.dart';

typedef AccelEventStreamFactory =
    Stream<AccelerometerEvent> Function(Duration samplingPeriod);

/// Acelerómetro real con `sensors_plus` (Req. 4.1, 4.4, 4.9, 15.3).
///
/// Si el plugin no está disponible (`MissingPluginException`) devuelve un
/// [UnsupportedFailure] tipado; nunca cambia a una implementación simulada.
class RealAccelerometerService implements AccelerometerService {
  RealAccelerometerService({
    AccelEventStreamFactory? streamFactory,
    DateTime Function()? clock,
  }) : _factory = streamFactory ?? _defaultFactory,
       _clock = clock ?? DateTime.now;

  final AccelEventStreamFactory _factory;
  final DateTime Function() _clock;

  static Stream<AccelerometerEvent> _defaultFactory(Duration period) =>
      accelerometerEventStream(samplingPeriod: period);

  @override
  Stream<Result<AccelSample>> watch(SamplingRate rate) async* {
    try {
      final events = _factory(Duration(milliseconds: rate.milliseconds));
      await for (final e in events) {
        yield right(AccelSample(x: e.x, y: e.y, z: e.z, at: _clock()));
      }
    } on MissingPluginException {
      yield left(const UnsupportedFailure('Acelerómetro no disponible'));
    } on PlatformException catch (e) {
      yield left(UnsupportedFailure(e.message ?? 'Acelerómetro no disponible'));
    } on Object {
      yield left(const UnknownFailure('Error leyendo el acelerómetro'));
    }
  }
}
