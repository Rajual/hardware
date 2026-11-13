import '../entities/sampling_rate.dart';
import '../failures/hardware_failure.dart';

/// Muestra de 3 ejes del magnetometer.
class MagnetometerSample {
  const MagnetometerSample({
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

abstract interface class MagnetometerService {
  Stream<Result<MagnetometerSample>> watch(SamplingRate rate);
}
