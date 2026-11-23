import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';

/// Muestra de 3 ejes del giroscopio en rad/s.
class GyroscopeSample {
  const GyroscopeSample({
    required this.x,
    required this.y,
    required this.z,
    required this.at,
  });
  final double x;
  final double y;
  final double z;
  final DateTime at;
}

abstract interface class GyroscopeService {
  Stream<Result<GyroscopeSample>> watch(SamplingRate rate);
}
