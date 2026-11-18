import 'package:hardware/domain/entities/learning/challenge.dart';

export 'package:hardware/domain/entities/learning/challenge.dart'
    show StepAdvance, StepDetector;

/// Hueco máximo entre observaciones antes de considerarlo una pausa.
const Duration kChallengePauseGap = Duration(seconds: 2);

bool _defaultIsValid(Object? observation) =>
    observation is num ? observation.isFinite : true;

/// Motor de retos guiados.
///
/// Calcula el estado únicamente con las observaciones y las marcas de tiempo
/// de las muestras (nunca lee el reloj real). Los detectores son inmutables;
/// el motor guarda el detector vigente de cada paso y lo reinicia en
/// [start], [retryStep] y [reset], de modo que procesar la misma secuencia
/// desde [start] produce siempre el mismo [ChallengeProgress].
class ChallengeEngine<O> {
  /// [isValid] decide si una observación es utilizable (todos sus componentes
  /// numéricos finitos). Por defecto solo valida observaciones numéricas.
  ChallengeEngine(
    List<StepSpec<O>> steps, {
    bool Function(O observation)? isValid,
  }) : assert(steps.isNotEmpty, 'Un reto necesita al menos un paso'),
       _specs = List.unmodifiable(steps),
       _isValid = isValid ?? _defaultIsValid,
       _detectors = steps.map((s) => s.detector).toList();

  final List<StepSpec<O>> _specs;
  final bool Function(O observation) _isValid;
  final List<StepDetector<O>> _detectors;

  /// Inicia el reto: primer paso en curso, los demás pendientes.
  ChallengeProgress start() {
    for (var i = 0; i < _specs.length; i++) {
      _detectors[i] = _specs[i].detector.reset();
    }
    return ChallengeProgress(
      steps: [
        StepStatus.inProgress,
        for (var i = 1; i < _specs.length; i++) StepStatus.pending,
      ],
      currentIndex: 0,
    );
  }

  /// Igual a [start].
  ChallengeProgress reset() => start();

  /// Procesa una observación con la marca de tiempo de la muestra [at].
  ChallengeProgress advance(ChallengeProgress p, O observation, DateTime at) {
    final index = p.currentIndex;
    if (index < 0 || index >= _specs.length) return p;
    if (p.steps[index] != StepStatus.inProgress) return p;
    if (!_isValid(observation)) return p;
    final last = p.lastObservationAt;
    if (last != null && at.isBefore(last)) return p;

    // Primera observación del paso: fija el inicio, sin pausa acumulada.
    var startedAt = p.currentStartedAt;
    var paused = p.pausedTotal;
    if (startedAt == null) {
      startedAt = at;
      paused = Duration.zero;
    } else if (last != null) {
      final gap = at.difference(last);
      if (gap > kChallengePauseGap) paused += gap;
    }

    final elapsed = at.difference(startedAt) - paused;
    if (elapsed > Duration(seconds: _specs[index].timeoutSeconds)) {
      return p.copyWith(
        steps: _replace(p.steps, index, StepStatus.timedOut),
        currentStartedAt: startedAt,
        pausedTotal: paused,
        lastObservationAt: at,
      );
    }

    final result = _detectors[index].advance(observation, at);
    _detectors[index] = result.next;

    if (!result.done) {
      return p.copyWith(
        currentProgress: _clamp01(result.progress),
        currentStartedAt: startedAt,
        pausedTotal: paused,
        lastObservationAt: at,
      );
    }

    final steps = _replace(p.steps, index, StepStatus.completed);
    return _moveNext(
      p,
      steps,
      index,
      startedAt: at,
      lastObservationAt: at,
    );
  }

  /// Omite el paso en curso sin contarlo como completado.
  ChallengeProgress skip(ChallengeProgress p) {
    final index = p.currentIndex;
    if (index < 0 || index >= _specs.length) return p;
    final status = p.steps[index];
    if (status != StepStatus.inProgress && status != StepStatus.timedOut) {
      return p;
    }
    return _moveNext(
      p,
      _replace(p.steps, index, StepStatus.skipped),
      index,
      lastObservationAt: p.lastObservationAt,
    );
  }

  /// Reintenta un paso agotado: vuelve a en curso con el detector reiniciado.
  ChallengeProgress retryStep(ChallengeProgress p) {
    final index = p.currentIndex;
    if (index < 0 || index >= _specs.length) return p;
    if (p.steps[index] != StepStatus.timedOut) return p;
    _detectors[index] = _specs[index].detector.reset();
    return p.copyWith(
      steps: _replace(p.steps, index, StepStatus.inProgress),
      currentProgress: 0,
      clearCurrentStartedAt: true,
      pausedTotal: Duration.zero,
    );
  }

  ChallengeProgress _moveNext(
    ChallengeProgress p,
    List<StepStatus> steps,
    int index, {
    DateTime? startedAt,
    DateTime? lastObservationAt,
  }) {
    final next = index + 1;
    if (next >= _specs.length) {
      return ChallengeProgress(
        steps: steps,
        lastObservationAt: lastObservationAt,
      );
    }
    _detectors[next] = _specs[next].detector.reset();
    return ChallengeProgress(
      steps: _replace(steps, next, StepStatus.inProgress),
      currentIndex: next,
      currentStartedAt: startedAt,
      lastObservationAt: lastObservationAt,
    );
  }

  static List<StepStatus> _replace(
    List<StepStatus> steps,
    int index,
    StepStatus status,
  ) {
    final copy = List<StepStatus>.of(steps);
    copy[index] = status;
    return List.unmodifiable(copy);
  }

  static double _clamp01(double v) => v.isNaN ? 0 : v.clamp(0.0, 1.0);
}
