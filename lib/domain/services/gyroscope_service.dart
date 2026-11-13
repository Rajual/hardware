import '../entities/sampling_rate.dart';
import '../failures/hardware_failure.dart';

/// Muestra de 3 ejes del gyroscope.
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
