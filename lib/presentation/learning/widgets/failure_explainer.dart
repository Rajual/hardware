import 'package:flutter/material.dart';
import 'package:hardware/core/logging/secure_logger.dart';
import 'package:hardware/core/theme/app_theme.dart';
import 'package:hardware/domain/entities/learning/failure_explanation.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';

/// Explica un fallo de hardware en lenguaje claro (Req. 7.1, 7.4–7.8).
///
/// Muestra la causa y las acciones sugeridas; el mensaje técnico original
/// queda en un bloque plegable y siempre pasa por [SecureLogger.mask].
class FailureExplainer extends StatelessWidget {
  const FailureExplainer({
    required this.explanation,
    this.technicalDetail,
    this.onRetry,
    this.onOpenSettings,
    super.key,
  });

  final FailureExplanation explanation;

  /// Mensaje técnico sin enmascarar; se enmascara antes de mostrarse.
  final String? technicalDetail;

  /// Reintento del hardware. Se muestra si la explicación lo sugiere.
  final VoidCallback? onRetry;

  /// Abre los ajustes del sistema cuando la explicación lo sugiere.
  final VoidCallback? onOpenSettings;

  static const Size _minButton = Size(48, 48);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final actions = explanation.actions;
    final canRetry =
        onRetry != null &&
        (actions.contains(SuggestedAction.retry) ||
            actions.contains(SuggestedAction.waitAndRetry));
    final canOpenSettings =
        onOpenSettings != null &&
        actions.contains(SuggestedAction.openSettings);
    final detail = technicalDetail == null || technicalDetail!.isEmpty
        ? null
        : SecureLogger.mask(technicalDetail!, const []);
    final style = TextStyle(
      fontSize: kMinFontSize,
      color: scheme.onErrorContainer,
    );

    return Semantics(
      container: true,
      liveRegion: true,
      child: Card(
        color: scheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LearningTexts.failureCause(explanation.cause),
                key: const Key('failure_cause'),
                style: style.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (final action in actions)
                if (action != SuggestedAction.retry)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(LearningTexts.action(action), style: style),
                  ),
              if (canRetry || canOpenSettings) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (canRetry)
                      FilledButton(
                        key: const Key('failure_retry'),
                        style: FilledButton.styleFrom(minimumSize: _minButton),
                        onPressed: onRetry,
                        child: const Text(
                          LearningTexts.retry,
                          style: TextStyle(fontSize: kMinFontSize),
                        ),
                      ),
                    if (canOpenSettings)
                      OutlinedButton(
                        key: const Key('failure_open_settings'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: _minButton,
                        ),
                        onPressed: onOpenSettings,
                        child: Text(
                          LearningTexts.action(SuggestedAction.openSettings),
                          style: const TextStyle(fontSize: kMinFontSize),
                        ),
                      ),
                  ],
                ),
              ],
              if (detail != null)
                ExpansionTile(
                  key: const Key('failure_technical_detail'),
                  tilePadding: EdgeInsets.zero,
                  title: Text(LearningTexts.technicalDetail, style: style),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SelectableText(
                        detail,
                        key: const Key('failure_technical_text'),
                        style: style.copyWith(fontFamily: 'monospace'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
