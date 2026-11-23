import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/atoms/ds_eyebrow.dart';
import 'package:hardware/core/design_system/atoms/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Organismo O8: Encabezado diagnóstico de resumen del dispositivo (Stitch ORG-02)
/// en tarjeta mecanizada con caja de ícono, contador tabular y barra de acciones.
class DsDeviceSummaryHeader extends StatelessWidget {
  const DsDeviceSummaryHeader({
    required this.eyebrow,
    required this.subtitle,
    required this.summaryText,
    required this.actions,
    this.summaryKey,
    this.notice,
    this.controls,
    super.key,
  });

  final String eyebrow;
  final String subtitle;
  final String summaryText;
  final List<Widget> actions;
  final Key? summaryKey;
  final Widget? notice;
  final Widget? controls;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: DsSpacing.md),
      padding: DsSpacing.cardPadding,
      decoration: BoxDecoration(
        color: ds.highContrast ? ds.neutralBg : Colors.white,
        borderRadius: DsRadius.lgAll,
        border: Border.all(
          color: ds.subtleBorder,
          width: ds.highContrast ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DsIconBox(
                icon: Icons.smartphone_rounded,
                size: 48,
                iconSize: 26,
              ),
              const SizedBox(width: DsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DsEyebrow(text: eyebrow, showDot: true),
                    const SizedBox(height: DsSpacing.xs),
                    Text(
                      summaryText,
                      key: summaryKey,
                      style: TextStyle(
                        fontSize: kMinFontSize + 2,
                        fontWeight: FontWeight.w700,
                        fontFeatures: DsTypography.tabularFigures,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle, style: DsTypography.bodyMuted(context)),
                  ],
                ),
              ),
            ],
          ),
          if (notice != null) ...[
            const SizedBox(height: DsSpacing.sm),
            notice!,
          ],
          if (controls != null) ...[
            const SizedBox(height: DsSpacing.sm),
            controls!,
          ],
          const SizedBox(height: DsSpacing.md),
          Divider(
            height: 1,
            thickness: 1,
            color: ds.subtleBorder.withValues(alpha: 0.75),
          ),
          const SizedBox(height: DsSpacing.md),
          Wrap(
            spacing: DsSpacing.md,
            runSpacing: DsSpacing.md,
            children: actions,
          ),
        ],
      ),
    );
  }
}
