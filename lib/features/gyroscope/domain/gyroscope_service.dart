import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';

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

// Umbrales angulares propios del giroscopio.
const double kTurnTargetDegrees = 90;
const double kTurnToleranceDegrees = 10;
const double kMaxIntegrationDtSeconds = 1;
