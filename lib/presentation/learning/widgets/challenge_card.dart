import 'package:flutter/material.dart';
import 'package:hardware/core/theme/app_theme.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';

/// Tarjeta del reto guiado: pasos, progreso y controles (Req. 7.6, 15.1–15.4).
class ChallengeCard extends StatelessWidget {
  const ChallengeCard({
    required this.steps,
    required this.progress,
    this.started,
    this.onStart,
    this.onSkip,
    this.onRetry,
    this.onReset,
    super.key,
  });

  /// Claves de los pasos, en el mismo orden que `progress.steps`.
  final List<StepKey> steps;
  final ChallengeProgress progress;

  /// Si el reto ya se inició. Por defecto se deduce del progreso.
  final bool? started;

  final VoidCallback? onStart;
  final VoidCallback? onSkip;
  final VoidCallback? onRetry;
  final VoidCallback? onReset;

  static const Size _minButton = Size(48, 48);

  bool get _started =>
      started ??
      (progress.lastObservationAt != null ||
          progress.steps.any(
            (s) =>
                s == StepStatus.completed ||
                s == StepStatus.skipped ||
                s == StepStatus.timedOut,
          ));

  /// Porcentaje entero del progreso global del reto.
  int get _percent {
    final n = progress.steps.length;
    if (n == 0) return 0;
    var done = 0.0;
    for (var i = 0; i < n; i++) {
      final s = progress.steps[i];
      if (s == StepStatus.completed || s == StepStatus.skipped) {
        done += 1;
      } else if (i == progress.currentIndex && s == StepStatus.inProgress) {
        final p = progress.currentProgress;
        done += p.isFinite ? p.clamp(0.0, 1.0) : 0.0;
      }
    }
    return (done / n * 100).round().clamp(0, 100);
  }

  String get _announcement {
    if (progress.isCompleted) return LearningTexts.challengeCompleted;
    final i = progress.currentIndex;
    if (i >= 0 && i < progress.steps.length) {
      if (progress.steps[i] == StepStatus.timedOut) {
        return LearningTexts.stepTimedOut;
      }
    }
    final completed = progress.steps
        .where((s) => s == StepStatus.completed)
        .length;
    return completed > 0 ? LearningTexts.stepCompleted : '';
  }

  @override
  Widget build(BuildContext context) {
    final count = steps.length < progress.steps.length
        ? steps.length
        : progress.steps.length;
    final i = progress.currentIndex;
    final status = i >= 0 && i < progress.steps.length
        ? progress.steps[i]
        : null;
    final started = _started;
    final timedOut = status == StepStatus.timedOut;
    final canSkip =
        onSkip != null &&
        (status == StepStatus.inProgress || status == StepStatus.timedOut);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: const Text(
                LearningTexts.challengeTitle,
                style: TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (var k = 0; k < count; k++) _stepRow(k),
            const SizedBox(height: 8),
            Semantics(
              container: true,
              label: 'Progreso del reto',
              value: '$_percent %',
              child: ExcludeSemantics(
                child: LinearProgressIndicator(
                  key: const Key('challenge_progress'),
                  value: _percent / 100,
                  minHeight: 8,
                ),
              ),
            ),
            Semantics(
              liveRegion: true,
              container: true,
              label: _announcement,
              child: _announcement.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ExcludeSemantics(
                        child: Text(
                          _announcement,
                          key: const Key('challenge_announcement'),
                          style: const TextStyle(fontSize: kMinFontSize),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!started && onStart != null)
                  _button(
                    const Key('challenge_start'),
                    LearningTexts.start,
                    onStart,
                    filled: true,
                  ),
                if (canSkip)
                  _button(
                    const Key('challenge_skip'),
                    LearningTexts.skip,
                    onSkip,
                  ),
                if (timedOut && onRetry != null)
                  _button(
                    const Key('challenge_retry'),
                    LearningTexts.retry,
                    onRetry,
                    filled: true,
                  ),
                if (started && onReset != null)
                  _button(
                    const Key('challenge_reset'),
                    LearningTexts.reset,
                    onReset,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepRow(int index) {
    final status = progress.steps[index];
    final text = LearningTexts.stepInstruction(steps[index]);
    final statusText = LearningTexts.stepStatus(status);
    final current = index == progress.currentIndex;
    final inProgress = current && status == StepStatus.inProgress;
    final suffix = inProgress
        ? ', ${LearningTexts.progressPercent(progress.currentProgress)}'
        : '';
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Paso ${index + 1} de ${steps.length}: $text $statusText$suffix',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(_icon(status), size: kMinFontSize + 4),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${index + 1}. $text ($statusText)',
                style: TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: current ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static IconData _icon(StepStatus s) {
    switch (s) {
      case StepStatus.pending:
        return Icons.radio_button_unchecked;
      case StepStatus.inProgress:
        return Icons.play_circle_outline;
      case StepStatus.completed:
        return Icons.check_circle_outline;
      case StepStatus.timedOut:
        return Icons.timer_off_outlined;
      case StepStatus.skipped:
        return Icons.skip_next_outlined;
    }
  }

  Widget _button(
    Key key,
    String label,
    VoidCallback? onPressed, {
    bool filled = false,
  }) {
    final child = Text(label, style: const TextStyle(fontSize: kMinFontSize));
    return filled
        ? FilledButton(
            key: key,
            style: FilledButton.styleFrom(minimumSize: _minButton),
            onPressed: onPressed,
            child: child,
          )
        : OutlinedButton(
            key: key,
            style: OutlinedButton.styleFrom(minimumSize: _minButton),
            onPressed: onPressed,
            child: child,
          );
  }
}
