import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';

/// Encabezado compacto minimalista de resumen de disponibilidad.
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

    final avail = availableCount;
    final total = totalCount;
    final ratio = (avail != null && total != null && total > 0)
        ? (avail / total).clamp(0.0, 1.0)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: DsSpacing.sm + 2),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: hc ? 1 : 0),
        gradient: hc
            ? null
            : const LinearGradient(colors: [Colors.white, Colors.white]),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hc ? ds.subtleBorder : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  summaryText,
                  key: summaryKey,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                    fontFeatures: DsTypography.tabularFigures,
                  ),
                ),
              ),
              if (ratio != null) ...[
                const SizedBox(width: DsSpacing.md),
                SizedBox(
                  width: 112,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 6,
                      backgroundColor: hc
                          ? scheme.onSurface.withValues(alpha: 0.2)
                          : const Color(0xFFE5E7EB),
                      valueColor: AlwaysStoppedAnimation<Color>(scheme.primary),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (notice != null) ...[
            const SizedBox(height: DsSpacing.xs + 2),
            notice!,
          ],
          if (controls != null) ...[
            const SizedBox(height: DsSpacing.sm),
            controls!,
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: DsSpacing.sm),
            Wrap(
              spacing: DsSpacing.sm,
              runSpacing: DsSpacing.sm,
              children: actions,
            ),
          ],
        ],
      ),
    );
  }
}
