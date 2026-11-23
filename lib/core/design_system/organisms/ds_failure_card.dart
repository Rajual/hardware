import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/atoms/ds_action_button.dart';
import 'package:hardware/core/design_system/molecules/ds_banner.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';

/// Organismo O6: Tarjeta de error/fallo de hardware con acciones sugeridas
/// y detalle técnico desplegable opcional.
class DsFailureCard extends StatelessWidget {
  const DsFailureCard({
    required this.message,
    this.title,
    this.retryLabel = 'Reintentar',
    this.onRetry,
    this.retryKey,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.secondaryActionKey,
    this.technicalDetail,
    this.technicalDetailTitle = 'Detalle técnico',
    super.key,
  });

  final String message;
  final String? title;
  final String retryLabel;
  final VoidCallback? onRetry;
  final Key? retryKey;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final Key? secondaryActionKey;
  final String? technicalDetail;
  final String technicalDetailTitle;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context).forTone(DsTone.danger);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DsBanner(
          title: title,
          message: message,
          tone: DsTone.danger,
          actions: [
            if (onRetry != null)
              DsActionButton(
                key: retryKey,
                label: retryLabel,
                icon: Icons.refresh,
                onPressed: onRetry,
              ),
            if (onSecondaryAction != null && secondaryActionLabel != null)
              DsActionButton(
                key: secondaryActionKey,
                label: secondaryActionLabel!,
                variant: DsButtonVariant.secondary,
                onPressed: onSecondaryAction,
              ),
          ],
        ),
        if (technicalDetail != null && technicalDetail!.isNotEmpty) ...[
          const SizedBox(height: DsSpacing.xs),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(
              technicalDetailTitle,
              style: TextStyle(fontSize: kMinFontSize, color: ds.foreground),
            ),
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SelectableText(
                  technicalDetail!,
                  style: TextStyle(
                    fontSize: kMinFontSize,
                    fontFamily: 'monospace',
                    color: ds.foreground,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
