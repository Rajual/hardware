import 'package:equatable/equatable.dart';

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

/// Estado de un paso dentro de un reto.
enum StepStatus { pending, inProgress, completed, timedOut, skipped }

/// Resultado de avanzar un detector con una observación.
class StepAdvance<O> {
  const StepAdvance({
    required this.next,
    required this.progress,
    required this.done,
  });

  /// Nuevo estado del detector.
  final StepDetector<O> next;

  /// Progreso en [0, 1].
  final double progress;

  /// Verdadero cuando la condición del paso se cumplió.
  final bool done;
}

/// Detector inmutable de un paso. Sin reloj ni efectos laterales.
abstract interface class StepDetector<O> {
  StepAdvance<O> advance(O observation, DateTime at);
  StepDetector<O> reset();
}

/// Definición de un paso: identificador, instrucción en español, tiempo
/// máximo y detector.
class StepSpec<O> {
  const StepSpec({
    required this.id,
    required this.instruction,
    required this.timeoutSeconds,
    required this.detector,
  });

  final String id;
  final String instruction;
  final int timeoutSeconds;
  final StepDetector<O> detector;
}

/// Progreso observable de un reto.
class ChallengeProgress extends Equatable {
  const ChallengeProgress({
    required this.steps,
    this.currentIndex = -1,
    this.currentProgress = 0,
    this.currentStartedAt,
    this.pausedTotal = Duration.zero,
    this.lastObservationAt,
  });

  final List<StepStatus> steps;

  /// Índice del paso en curso; -1 cuando no hay paso en curso.
  final int currentIndex;

  /// Progreso del paso en curso, en [0, 1].
  final double currentProgress;
  final DateTime? currentStartedAt;

  /// Huecos descontados del tiempo del paso (pausas).
  final Duration pausedTotal;
  final DateTime? lastObservationAt;

  /// Todos los pasos completados u omitidos y al menos uno completado.
  bool get isCompleted =>
      steps.isNotEmpty &&
      steps.every(
        (s) => s == StepStatus.completed || s == StepStatus.skipped,
      ) &&
      steps.any((s) => s == StepStatus.completed);

  ChallengeProgress copyWith({
    List<StepStatus>? steps,
    int? currentIndex,
    double? currentProgress,
    DateTime? currentStartedAt,
    bool clearCurrentStartedAt = false,
    Duration? pausedTotal,
    DateTime? lastObservationAt,
    bool clearLastObservationAt = false,
  }) {
    return ChallengeProgress(
      steps: steps ?? this.steps,
      currentIndex: currentIndex ?? this.currentIndex,
      currentProgress: currentProgress ?? this.currentProgress,
      currentStartedAt: clearCurrentStartedAt
          ? null
          : (currentStartedAt ?? this.currentStartedAt),
      pausedTotal: pausedTotal ?? this.pausedTotal,
      lastObservationAt: clearLastObservationAt
          ? null
          : (lastObservationAt ?? this.lastObservationAt),
    );
  }

  @override
  List<Object?> get props => [
    steps,
    currentIndex,
    currentProgress,
    currentStartedAt,
    pausedTotal,
    lastObservationAt,
  ];
}
