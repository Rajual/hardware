import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/core/sensor_stream/sensor_stream_adapter.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../domain/gyroscope_service.dart';

typedef GyroEventStreamFactory =
    Stream<GyroscopeEvent> Function(Duration samplingPeriod);

/// Giroscopio real con `sensors_plus` (Req. 7.1, 7.8).
///
/// Sin el sensor o el plugin disponible, devuelve un [UnsupportedFailure]
/// tipado; nunca cambia a una implementación simulada.
class RealGyroscopeService implements GyroscopeService {
  RealGyroscopeService({
    GyroEventStreamFactory? streamFactory,
    DateTime Function()? clock,
  }) : _factory = streamFactory ?? _defaultFactory,
       _clock = clock ?? DateTime.now;

  final GyroEventStreamFactory _factory;
  final DateTime Function() _clock;

  static Stream<GyroscopeEvent> _defaultFactory(Duration p) =>
      gyroscopeEventStream(samplingPeriod: p);

  @override
  Stream<Result<GyroscopeSample>> watch(SamplingRate rate) =>
      adaptSensorStream<GyroscopeEvent, GyroscopeSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => GyroscopeSample(x: e.x, y: e.y, z: e.z, at: _clock()),
        sensorName: 'el giroscopio',
      );
}
