import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/components/ds_badge.dart';
import 'package:hardware/core/design_system/components/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/sensor/challenge_engine.dart';
import 'package:hardware/core/sensor/learning_texts.dart';

/// Tarjeta del reto guiado (Req. 7.6, 15.1–15.4, Stitch ORG-10):
/// pasos en tarjetas mecanizadas por estado, barra de progreso y controles.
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
  final List<String> steps;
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
    final ds = DsSemanticColors.of(context);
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
    final completedCount = progress.steps
        .where((s) => s == StepStatus.completed || s == StepStatus.skipped)
        .length;

    return Card(
      child: Padding(
        padding: DsSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: DsSpacing.sm,
              runSpacing: DsSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const DsIconBox(
                  icon: Icons.flag_outlined,
                  tone: DsTone.info,
                  size: 36,
                  iconSize: 20,
                ),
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
                DsBadge(
                  label: '$completedCount / $count',
                  tone: progress.isCompleted ? DsTone.success : DsTone.info,
                ),
              ],
            ),
            const SizedBox(height: DsSpacing.sm + 2),
            Divider(
              height: 1,
              thickness: 1,
              color: ds.subtleBorder.withValues(alpha: 0.75),
            ),
            const SizedBox(height: DsSpacing.md),
            for (var k = 0; k < count; k++) ...[
              if (k > 0) const SizedBox(height: DsSpacing.sm),
              _stepRow(context, k),
            ],
            const SizedBox(height: DsSpacing.md),
            Semantics(
              container: true,
              label: 'Progreso del reto',
              value: '$_percent %',
              child: ExcludeSemantics(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: DsRadius.pillAll,
                    border: Border.all(color: ds.subtleBorder),
                  ),
                  child: ClipRRect(
                    borderRadius: DsRadius.pillAll,
                    child: LinearProgressIndicator(
                      key: const Key('challenge_progress'),
                      value: _percent / 100,
                      minHeight: 8,
                      backgroundColor: ds.neutralBg,
                    ),
                  ),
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
                      padding: const EdgeInsets.only(top: DsSpacing.sm),
                      child: ExcludeSemantics(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(DsSpacing.sm + 2),
                          decoration: BoxDecoration(
                            color: progress.isCompleted
                                ? ds.successBg
                                : ds.infoBg,
                            borderRadius: DsRadius.smAll,
                            border: Border.all(
                              color: progress.isCompleted
                                  ? ds.successBorder
                                  : ds.infoBorder,
                            ),
                          ),
                          child: Text(
                            _announcement,
                            key: const Key('challenge_announcement'),
                            style: TextStyle(
                              fontSize: kMinFontSize,
                              fontWeight: FontWeight.w600,
                              color: progress.isCompleted
                                  ? ds.successFg
                                  : ds.infoFg,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: DsSpacing.md),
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

  Widget _stepRow(BuildContext context, int index) {
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final status = progress.steps[index];
    final text = steps[index];
    final statusText = LearningTexts.stepStatus(status);
    final current = index == progress.currentIndex;
    final inProgress = current && status == StepStatus.inProgress;
    final completed = status == StepStatus.completed;
    final suffix = inProgress
        ? ', ${LearningTexts.progressPercent(progress.currentProgress)}'
        : '';

    final Color bg;
    final Color border;
    final Color fg;
    if (completed) {
      bg = ds.successBg;
      border = ds.successBorder;
      fg = ds.successFg;
    } else if (current) {
      bg = ds.highContrast ? ds.neutralBg : Colors.white;
      border = scheme.primary;
      fg = scheme.onSurface;
    } else {
      bg = ds.neutralBg;
      border = ds.subtleBorder;
      fg = ds.neutralFg;
    }

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Paso ${index + 1} de ${steps.length}: $text $statusText$suffix',
      child: Container(
        padding: const EdgeInsets.all(DsSpacing.sm + 2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: DsRadius.mdAll,
          border: Border.all(color: border, width: current ? 1.5 : 1.0),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              _icon(status),
              size: kMinFontSize + 4,
              color: completed
                  ? ds.successFg
                  : (current ? scheme.primary : fg),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${index + 1}. $text ($statusText)',
                style: TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: current || completed
                      ? FontWeight.bold
                      : FontWeight.normal,
                  color: fg,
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
    final shape = RoundedRectangleBorder(borderRadius: DsRadius.lgAll);
    final child = Text(label, style: const TextStyle(fontSize: kMinFontSize));
    return filled
        ? FilledButton(
            key: key,
            style: FilledButton.styleFrom(minimumSize: _minButton, shape: shape),
            onPressed: onPressed,
            child: child,
          )
        : OutlinedButton(
            key: key,
            style: OutlinedButton.styleFrom(
              minimumSize: _minButton,
              shape: shape,
            ),
            onPressed: onPressed,
            child: child,
          );
  }
}

/// Cubit del reto guiado de una demo.
///
/// No abre suscripciones: la vista le entrega las observaciones con la marca
/// de tiempo de la muestra. Toda la lógica vive en [ChallengeEngine].
class ChallengeCubit<O> extends Cubit<ChallengeProgress> {
  ChallengeCubit(ChallengeEngine<O> engine)
    : _engine = engine,
      super(engine.start());

  final ChallengeEngine<O> _engine;

  /// Procesa una observación y emite el progreso solo si cambió.
  void observe(O observation, DateTime at) {
    emit(_engine.advance(state, observation, at));
  }

  /// Omite el paso en curso.
  void skip() => emit(_engine.skip(state));

  /// Reintenta el paso agotado.
  void retryStep() => emit(_engine.retryStep(state));

  /// Reinicia el reto desde el primer paso.
  void reset() => emit(_engine.reset());
}
