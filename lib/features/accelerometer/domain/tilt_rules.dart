import 'dart:math' as math;

import 'package:hardware/core/sensor/challenge_engine.dart';
// Umbrales propios del acelerómetro (m/s², grados y tiempos de retención).
const double kFlatMinZ = 9.3;
const double kFlatMaxXY = 0.8;
const double kFlatHoldSeconds = 1;
const double kTiltMinDegrees = 30;
const double kTiltHoldSeconds = 0.5;
const double kMinReliableMagnitude = 0.5;

/// Observación del acelerómetro (m/s²) consumida por los detectores.
class AccelObservation {
  const AccelObservation(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  /// Verdadero cuando los tres componentes son finitos.
  bool get isValid => x.isFinite && y.isFinite && z.isFinite;

  /// Magnitud del vector; 0 si la observación no es válida.
  double get magnitude =>
      isValid ? math.sqrt(x * x + y * y + z * z) : 0;

  /// Una lectura es fiable si es válida y su magnitud alcanza
  /// [kMinReliableMagnitude].
  bool get isReliable => isValid && magnitude >= kMinReliableMagnitude;
}

/// Postura del teléfono según el acelerómetro.
enum AccelPose {
  /// Boca arriba o boca abajo, dentro de las tolerancias del reto "plano".
  flat,

  /// Inclinación menor al umbral de [kTiltMinDegrees] sin ser plano.
  slightlyTilted,

  /// Inclinación de al menos [kTiltMinDegrees].
  tilted,

  /// Lectura no válida o de magnitud insuficiente.
  unreliable,
}

/// Ángulo de inclinación respecto de la posición plana, en grados [0, 90]:
/// `acos(|z| / magnitud)`.
///
/// Devuelve 0 cuando la magnitud es menor que [kMinReliableMagnitude] o el
/// vector no es finito (la lectura no es fiable; ver
/// [AccelObservation.isReliable]).
double tiltAngleDegrees(double x, double y, double z) {
  final obs = AccelObservation(x, y, z);
  if (!obs.isReliable) return 0;
  final ratio = (z.abs() / obs.magnitude).clamp(0.0, 1.0);
  return math.acos(ratio) * 180 / math.pi;
}

/// Indica si la observación cumple la condición "plano".
bool isFlat(AccelObservation o) =>
    o.isValid &&
    o.z.abs() >= kFlatMinZ &&
    o.x.abs() <= kFlatMaxXY &&
    o.y.abs() <= kFlatMaxXY;

/// Clasifica la postura del teléfono.
AccelPose classifyAccelPose(AccelObservation o) {
  if (!o.isReliable) return AccelPose.unreliable;
  if (isFlat(o)) return AccelPose.flat;
  final angle = tiltAngleDegrees(o.x, o.y, o.z);
  return angle >= kTiltMinDegrees
      ? AccelPose.tilted
      : AccelPose.slightlyTilted;
}

/// Detector con retención: la condición debe mantenerse de forma continua
/// durante [holdSeconds] según las marcas de tiempo de las muestras.
abstract class _HoldDetector implements StepDetector<AccelObservation> {
  const _HoldDetector({this.heldSince});

  /// Inicio del tramo continuo que cumple la condición.
  final DateTime? heldSince;

  double get holdSeconds;

  bool matches(AccelObservation observation);

  StepDetector<AccelObservation> withHeldSince(DateTime? heldSince);

  @override
  StepAdvance<AccelObservation> advance(
    AccelObservation observation,
    DateTime at,
  ) {
    if (!matches(observation)) {
      return StepAdvance(next: withHeldSince(null), progress: 0, done: false);
    }
    final start = heldSince ?? at;
    final elapsedSeconds = at.difference(start).inMicroseconds / 1e6;
    final done = elapsedSeconds >= holdSeconds;
    return StepAdvance(
      next: withHeldSince(start),
      progress: done ? 1 : (elapsedSeconds / holdSeconds).clamp(0.0, 1.0),
      done: done,
    );
  }

  @override
  StepDetector<AccelObservation> reset() => withHeldSince(null);
}

/// Paso "colocar el teléfono plano": |z| ≥ [kFlatMinZ] y |x|, |y| ≤
/// [kFlatMaxXY] durante [kFlatHoldSeconds].
class FlatDetector extends _HoldDetector {
  const FlatDetector({super.heldSince});

  @override
  double get holdSeconds => kFlatHoldSeconds;

  @override
  bool matches(AccelObservation observation) => isFlat(observation);

  @override
  StepDetector<AccelObservation> withHeldSince(DateTime? heldSince) =>
      FlatDetector(heldSince: heldSince);
}

/// Paso "inclinar el teléfono": ángulo ≥ [kTiltMinDegrees] durante
/// [kTiltHoldSeconds]. Las lecturas no fiables rompen la retención.
class TiltDetector extends _HoldDetector {
  const TiltDetector({super.heldSince});

  @override
  double get holdSeconds => kTiltHoldSeconds;

  @override
  bool matches(AccelObservation observation) =>
      observation.isReliable &&
      tiltAngleDegrees(observation.x, observation.y, observation.z) >=
          kTiltMinDegrees;

  @override
  StepDetector<AccelObservation> withHeldSince(DateTime? heldSince) =>
      TiltDetector(heldSince: heldSince);
}
