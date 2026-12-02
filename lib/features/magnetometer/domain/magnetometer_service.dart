import 'dart:math' as math;

import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';

/// Muestra de 3 ejes del magnetómetro en µT.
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

// Umbrales geomagnéticos propios del magnetómetro (µT y grados).
const double kNorthToleranceDegrees = 10;
const double kNorthHoldSeconds = 2;
const double kMinFieldMicroTesla = 25;
const double kMaxFieldMicroTesla = 65;

/// Orientación de la brújula en grados enteros 0–359 (Req. 7.4).
///
/// 0° = +X, crece hacia +Y. Entradas no finitas devuelven 0.
int compassDegrees(double x, double y) {
  if (!x.isFinite || !y.isFinite) return 0;
  final degrees = math.atan2(y, x) * 180 / math.pi;
  final rounded = degrees.round() % 360;
  return rounded < 0 ? rounded + 360 : rounded;
}
