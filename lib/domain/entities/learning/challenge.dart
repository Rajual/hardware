import 'package:equatable/equatable.dart';

/// Claves de los pasos de reto. El texto en español vive en la capa de
/// presentación (`LearningTexts`); el dominio solo conoce la clave.
///
/// Fase 1: acelerómetro, GPS y luz.
enum StepKey { accelFlat, accelTilt, walk20m, lightCover, lightUncover }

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

/// Definición de un paso: clave, tiempo máximo y detector.
class StepSpec<O> {
  const StepSpec({
    required this.id,
    required this.timeoutSeconds,
    required this.detector,
  });

  final StepKey id;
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
