import 'package:equatable/equatable.dart';

import 'tilt_rules.dart';

/// Claves de interpretación del acelerómetro.
enum InterpretationKey {
  accelFlat,
  accelTilted,
  accelFreeFall,
  accelUnusual,
  waiting,
}

/// Interpretación de una muestra del acelerómetro.
class Interpretation extends Equatable {
  const Interpretation({
    required this.key,
    this.values = const [],
    this.unusual = false,
  });

  final InterpretationKey key;
  final List<double> values;
  final bool unusual;

  @override
  List<Object?> get props => [key, values, unusual];
}

/// Magnitud (m/s²) por debajo de la cual se considera caída libre.
const double kFreeFallMagnitude = 2;

/// Magnitud (m/s²) por encima de la cual la fuerza es inusual (≈ 2 g).
const double kUnusualAccelMagnitude = 20;

const Interpretation _waiting = Interpretation(key: InterpretationKey.waiting);

/// Interpreta una lectura del acelerómetro (m/s²).
Interpretation interpretAccel(double x, double y, double z) {
  final obs = AccelObservation(x, y, z);
  if (!obs.isValid) return _waiting;
  final magnitude = obs.magnitude;
  if (magnitude < kFreeFallMagnitude) {
    return Interpretation(
      key: InterpretationKey.accelFreeFall,
      values: [magnitude],
      unusual: true,
    );
  }
  if (magnitude > kUnusualAccelMagnitude) {
    return Interpretation(
      key: InterpretationKey.accelUnusual,
      values: [magnitude],
      unusual: true,
    );
  }
  if (isFlat(obs)) {
    return Interpretation(key: InterpretationKey.accelFlat, values: [z]);
  }
  return Interpretation(
    key: InterpretationKey.accelTilted,
    values: [tiltAngleDegrees(x, y, z)],
  );
}
