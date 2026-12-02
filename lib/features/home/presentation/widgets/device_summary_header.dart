import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_eyebrow.dart';
import 'package:hardware/core/design_system/components/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';

/// Organismo O8: Encabezado diagnóstico de resumen del dispositivo (Stitch ORG-02)
/// en panel de telemetría compacto (`#0F172A` en modo estándar, superficie de
/// alto contraste en `ds.highContrast`), con insignia tabular, barra de
/// cobertura y controles compactos.
class DsDeviceSummaryHeader extends StatelessWidget {
  const DsDeviceSummaryHeader({
    required this.eyebrow,
    required this.subtitle,
    required this.summaryText,
    required this.actions,
    this.summaryKey,
    this.availableCount,
    this.totalCount,
    this.notice,
    this.controls,
    super.key,
  });

  final String eyebrow;
  final String subtitle;
  final String summaryText;
  final List<Widget> actions;
  final Key? summaryKey;
  final int? availableCount;
  final int? totalCount;
  final Widget? notice;
  final Widget? controls;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    final hc = ds.highContrast;

    final bgColor = hc ? ds.neutralBg : const Color(0xFF0F172A);
    final borderColor = hc ? ds.subtleBorder : const Color(0xFF1E293B);
    final headlineColor = hc ? scheme.onSurface : const Color(0xFFF8FAFC);
    final subtitleColor = hc
        ? scheme.onSurface.withValues(alpha: 0.85)
        : const Color(0xFF94A3B8);
    final dividerColor = hc
        ? ds.subtleBorder
        : const Color(0xFF334155).withValues(alpha: 0.8);

    final avail = availableCount;
    final total = totalCount;
    final ratio = (avail != null && total != null && total > 0)
        ? (avail / total).clamp(0.0, 1.0)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: DsSpacing.md),
      padding: DsSpacing.cardPadding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: DsRadius.lgAll,
        border: Border.all(
          color: borderColor,
          width: hc ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: DsSpacing.sm,
            runSpacing: DsSpacing.xs,
            children: [
              DsEyebrow(
                text: eyebrow,
                showDot: true,
                color: hc ? scheme.primary : const Color(0xFF34D399),
              ),
              if (avail != null && total != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DsSpacing.sm + 2,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: hc
                        ? ds.successBg
                        : const Color(0xFF064E3B).withValues(alpha: 0.75),
                    borderRadius: DsRadius.pillAll,
                    border: Border.all(
                      color: hc ? ds.successBorder : const Color(0xFF059669),
                    ),
                  ),
                  child: Text(
                    '$avail / $total ACTIVOS',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                      fontFeatures: DsTypography.tabularFigures,
                      color: hc ? ds.successFg : const Color(0xFF34D399),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: DsSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const DsIconBox(
                icon: Icons.smartphone_rounded,
                size: 44,
                iconSize: 24,
              ),
              const SizedBox(width: DsSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summaryText,
                      key: summaryKey,
                      style: TextStyle(
                        fontSize: kMinFontSize + 1,
                        fontWeight: FontWeight.w700,
                        fontFeatures: DsTypography.tabularFigures,
                        color: headlineColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: kMinFontSize,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (ratio != null) ...[
            const SizedBox(height: DsSpacing.sm + 2),
            ClipRRect(
              borderRadius: DsRadius.pillAll,
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor:
                    hc ? ds.subtleBorder : const Color(0xFF334155),
                valueColor: AlwaysStoppedAnimation<Color>(
                  hc ? scheme.primary : const Color(0xFF10B981),
                ),
              ),
            ),
          ],
          if (notice != null) ...[
            const SizedBox(height: DsSpacing.sm),
            DefaultTextStyle.merge(
              style: TextStyle(color: subtitleColor),
              child: IconTheme.merge(
                data: IconThemeData(color: subtitleColor, size: 18),
                child: notice!,
              ),
            ),
          ],
          if (controls != null) ...[
            const SizedBox(height: DsSpacing.sm),
            controls!,
          ],
          const SizedBox(height: DsSpacing.sm + 2),
          Divider(height: 1, thickness: 1, color: dividerColor),
          const SizedBox(height: DsSpacing.sm + 2),
          Wrap(
            spacing: DsSpacing.sm,
            runSpacing: DsSpacing.sm,
            children: actions,
          ),
        ],
      ),
    );
  }
}
