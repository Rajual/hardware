import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/core/sensor_stream/sensor_stream_adapter.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../domain/barometer_service.dart';

typedef BaroEventStreamFactory =
    Stream<BarometerEvent> Function(Duration samplingPeriod);

/// Barómetro real con `sensors_plus` (Req. 7.1, 7.8).
///
/// Sin el sensor o el plugin disponible, devuelve un [UnsupportedFailure]
/// tipado; nunca cambia a una implementación simulada.
class RealBarometerService implements BarometerService {
  RealBarometerService({
    BaroEventStreamFactory? streamFactory,
    DateTime Function()? clock,
  }) : _factory = streamFactory ?? _defaultFactory,
       _clock = clock ?? DateTime.now;

  final BaroEventStreamFactory _factory;
  final DateTime Function() _clock;

  static Stream<BarometerEvent> _defaultFactory(Duration p) =>
      barometerEventStream(samplingPeriod: p);

  @override
  Stream<Result<BarometerSample>> watch(SamplingRate rate) =>
      adaptSensorStream<BarometerEvent, BarometerSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => BarometerSample(hectopascals: e.pressure, at: _clock()),
        sensorName: 'el barómetro',
      );
}
