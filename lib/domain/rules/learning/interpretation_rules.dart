import 'package:hardware/domain/entities/learning/interpretation.dart';
import 'package:hardware/domain/rules/learning/learning_constants.dart';
import 'package:hardware/domain/rules/learning/light_rules.dart';
import 'package:hardware/domain/rules/learning/tilt_rules.dart';

/// Magnitud (m/s²) por debajo de la cual se considera caída libre.
const double kFreeFallMagnitude = 2;

/// Magnitud (m/s²) por encima de la cual la fuerza es inusual (≈ 2 g).
const double kUnusualAccelMagnitude = 20;

/// Iluminancia (lx) por encima de la cual la lectura es inusual.
const double kUnusualLux = 100000;

const Interpretation _waiting = Interpretation(key: InterpretationKey.waiting);

/// Interpreta una lectura del acelerómetro (m/s²).
///
/// Los valores asociados a cada clave son:
/// - `accelFlat`: componente Z.
/// - `accelTilted`: ángulo de inclinación en grados.
/// - `accelFreeFall` y `accelUnusual`: magnitud del vector.
///
/// Devuelve `waiting` si algún componente no es finito.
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

/// Interpreta una iluminancia en lux. El valor medido es el primer elemento
/// de `values`. Devuelve `waiting` si la lectura es inválida.
Interpretation interpretLux(double lux) {
  final category = classifyLux(lux);
  if (category == null) return _waiting;
  final key = switch (category) {
    LightCategory.dark => InterpretationKey.luxDark,
    LightCategory.indoor => InterpretationKey.luxIndoor,
    LightCategory.bright => InterpretationKey.luxBright,
  };
  return Interpretation(
    key: key,
    values: [lux],
    unusual: lux > kUnusualLux,
  );
}

/// Interpreta la precisión horizontal del GPS en metros. El valor medido es
/// el primer elemento de `values`. Una precisión peor que
/// [kMaxFixAccuracyMeters] se marca como inusual. Devuelve `waiting` si la
/// precisión es inválida.
Interpretation interpretGps(double accuracyMeters) {
  if (!accuracyMeters.isFinite || accuracyMeters < 0) return _waiting;
  final low = accuracyMeters > kMaxFixAccuracyMeters;
  return Interpretation(
    key: low
        ? InterpretationKey.gpsLowAccuracy
        : InterpretationKey.gpsGoodAccuracy,
    values: [accuracyMeters],
    unusual: low,
  );
}
