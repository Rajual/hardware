import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/infra/secure_logger.dart';
import 'package:hardware/core/learning/failure_explanation.dart';
import 'package:hardware/core/learning/learning_texts.dart';

/// Explica un fallo de hardware en lenguaje claro (Req. 7.1, 7.4–7.8, Stitch ORG-06)
/// con contenedor carmesí mecanizado, barra lateral de 4px y terminal oscuro
/// desplegable para el detalle técnico enmascarado por [SecureLogger.mask].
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
    final ds = DsSemanticColors.of(context);
    final danger = ds.forTone(DsTone.danger);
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
    final style = TextStyle(fontSize: kMinFontSize, color: danger.foreground);
    final buttonShape = RoundedRectangleBorder(borderRadius: DsRadius.lgAll);

    return Semantics(
      container: true,
      liveRegion: true,
      child: Card(
        color: danger.background,
        shape: RoundedRectangleBorder(
          borderRadius: DsRadius.lgAll,
          side: BorderSide(
            color: danger.border ?? danger.foreground,
            width: ds.highContrast ? 1.5 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Container(
          padding: DsSpacing.cardPadding,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: danger.foreground, width: 4),
            ),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: danger.foreground,
                      size: 24,
                    ),
                    const SizedBox(width: DsSpacing.sm),
                    Expanded(
                      child: Text(
                        LearningTexts.failureCause(explanation.cause),
                        key: const Key('failure_cause'),
                        style: style.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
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
                          style: FilledButton.styleFrom(
                            minimumSize: _minButton,
                            shape: buttonShape,
                          ),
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
                            shape: buttonShape,
                            foregroundColor: danger.foreground,
                            side: BorderSide(color: danger.foreground),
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
                    iconColor: danger.foreground,
                    collapsedIconColor: danger.foreground,
                    title: Text(LearningTexts.technicalDetail, style: style),
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(DsSpacing.md),
                        decoration: BoxDecoration(
                          color: ds.codeSurface,
                          borderRadius: DsRadius.smAll,
                          border: Border.all(color: ds.codeBorder),
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: SelectableText(
                            detail,
                            key: const Key('failure_technical_text'),
                            style: TextStyle(
                              fontSize: kMinFontSize,
                              fontFamily: 'monospace',
                              color: ds.onCodeSurface,
                            ),
                          ),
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
