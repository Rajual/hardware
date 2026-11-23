import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/core/sensor_stream/sensor_stream_adapter.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../domain/magnetometer_service.dart';

typedef MagnetEventStreamFactory =
    Stream<MagnetometerEvent> Function(Duration samplingPeriod);

/// Magnetómetro real con `sensors_plus` (Req. 7.1, 7.8).
///
/// Sin el sensor o el plugin disponible, devuelve un [UnsupportedFailure]
/// tipado; nunca cambia a una implementación simulada.
class RealMagnetometerService implements MagnetometerService {
  RealMagnetometerService({
    MagnetEventStreamFactory? streamFactory,
    DateTime Function()? clock,
  }) : _factory = streamFactory ?? _defaultFactory,
       _clock = clock ?? DateTime.now;

  final MagnetEventStreamFactory _factory;
  final DateTime Function() _clock;

  static Stream<MagnetometerEvent> _defaultFactory(Duration p) =>
      magnetometerEventStream(samplingPeriod: p);

  @override
  Stream<Result<MagnetometerSample>> watch(SamplingRate rate) =>
      adaptSensorStream<MagnetometerEvent, MagnetometerSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => MagnetometerSample(x: e.x, y: e.y, z: e.z, at: _clock()),
        sensorName: 'el magnetómetro',
      );
}
