import 'package:hardware/core/sensor/challenge_engine.dart';

import 'tilt_rules.dart';

// Umbrales de sacudida y conteo de pasos del acelerómetro.
const double kShakeThreshold = 12;
const int kShakeCount = 3;
const double kShakeWindowSeconds = 1.5;
const int kStepMinIntervalMs = 250;

/// Gravedad estándar (m/s²).
const double kStandardGravity = 9.80665;

/// Umbral por defecto para contar pasos (magnitud menos gravedad, m/s²).
const double kStepPeakThreshold = 2;

/// Contador inmutable de picos: cuenta cruces ascendentes de [threshold] en
/// la señal `magnitud − gravedad`, separados al menos [minIntervalMs].
///
/// - Sacudida: [PeakCounter.shake] queda `done` cuando hay al menos
///   [requiredCount] eventos dentro de [windowSeconds].
/// - Pasos: [PeakCounter.steps] cuenta con intervalo mínimo
///   [kStepMinIntervalMs] y no termina por sí solo.
class PeakCounter implements StepDetector<AccelObservation> {
  const PeakCounter({
    required this.threshold,
    required this.minIntervalMs,
    this.requiredCount,
    this.windowSeconds,
    this.count = 0,
    this.events = const [],
    this.wasAbove = false,
    this.lastEventAt,
  });

  /// Sacudida: [kShakeCount] picos sobre [kShakeThreshold] en
  /// [kShakeWindowSeconds].
  const PeakCounter.shake()
    : this(
        threshold: kShakeThreshold,
        minIntervalMs: 0,
        requiredCount: kShakeCount,
        windowSeconds: kShakeWindowSeconds,
      );

  /// Pasos: picos separados al menos [kStepMinIntervalMs].
  const PeakCounter.steps({double threshold = kStepPeakThreshold})
    : this(threshold: threshold, minIntervalMs: kStepMinIntervalMs);

  final double threshold;
  final int minIntervalMs;

  /// Eventos necesarios dentro de la ventana; `null` si solo se cuenta.
  final int? requiredCount;
  final double? windowSeconds;

  /// Total de eventos contados desde el último reinicio.
  final int count;

  /// Marcas de los eventos recientes (dentro de la ventana, si existe).
  final List<DateTime> events;

  /// La muestra anterior estaba por encima del umbral.
  final bool wasAbove;
  final DateTime? lastEventAt;

  /// Señal evaluada: magnitud menos gravedad.
  static double signalOf(AccelObservation o) => o.magnitude - kStandardGravity;

  @override
  StepAdvance<AccelObservation> advance(
    AccelObservation observation,
    DateTime at,
  ) {
    if (!observation.isValid) {
      return StepAdvance(next: this, progress: _progress(events), done: false);
    }
    final above = signalOf(observation) > threshold;
    var newCount = count;
    var newEvents = events;
    var newLast = lastEventAt;

    final crossed = above && !wasAbove;
    final spaced =
        lastEventAt == null ||
        at.difference(lastEventAt!).inMilliseconds >= minIntervalMs;
    if (crossed && spaced) {
      newCount++;
      newLast = at;
      newEvents = [...events, at];
    }

    final window = windowSeconds;
    if (window != null) {
      final limit = (window * 1e6).round();
      newEvents = [
        for (final e in newEvents)
          if (at.difference(e).inMicroseconds <= limit) e,
      ];
    }

    final required = requiredCount;
    final done = required != null && newEvents.length >= required;
    return StepAdvance(
      next: PeakCounter(
        threshold: threshold,
        minIntervalMs: minIntervalMs,
        requiredCount: requiredCount,
        windowSeconds: windowSeconds,
        count: newCount,
        events: List.unmodifiable(newEvents),
        wasAbove: above,
        lastEventAt: newLast,
      ),
      progress: done ? 1 : _progress(newEvents),
      done: done,
    );
  }

  double _progress(List<DateTime> evs) {
    final required = requiredCount;
    if (required == null || required <= 0) return 0;
    return (evs.length / required).clamp(0.0, 1.0);
  }

  @override
  PeakCounter reset() => PeakCounter(
    threshold: threshold,
    minIntervalMs: minIntervalMs,
    requiredCount: requiredCount,
    windowSeconds: windowSeconds,
  );
}
