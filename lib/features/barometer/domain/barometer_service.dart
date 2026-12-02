import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';

class BarometerSample {
  const BarometerSample({required this.hectopascals, required this.at});
  final double hectopascals;
  final DateTime at;
}

abstract interface class BarometerService {
  Stream<Result<BarometerSample>> watch(SamplingRate rate);
}

// Constantes barométricas de cambio de piso (m).
const double kFloorHeightMeters = 3;
const double kFloorClimbMeters = 2.5;

/// Presión en hPa con exactamente un decimal (Req. 7.5).
String formatHectopascals(double value) {
  if (!value.isFinite) return '0.0';
  final text = value.toStringAsFixed(1);
  return text == '-0.0' ? '0.0' : text;
}
