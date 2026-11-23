import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Molécula M2: Tarjeta de metrología atómica (Stitch MOL·02)
/// con superficie blanca `#FFFFFF`, borde hairline `#E2E8F0` y cifra tabular.
class DsMetricTile extends StatelessWidget {
  const DsMetricTile({
    required this.label,
    required this.value,
    this.icon,
    this.subtitle,
    this.valueKey,
    this.accentColor,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? subtitle;
  final Key? valueKey;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    return Semantics(
      container: true,
      label: '$label: $value${subtitle != null ? ', $subtitle' : ''}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(DsSpacing.md),
        decoration: BoxDecoration(
          color: ds.highContrast ? ds.neutralBg : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ds.subtleBorder,
            width: ds.highContrast ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: accentColor ?? scheme.primary),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: kMinFontSize,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: DsSpacing.xs + 2),
            Text(
              value,
              key: valueKey,
              style: DsTypography.statValue(context, color: accentColor),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: DsSpacing.xs),
              Text(subtitle!, style: DsTypography.bodyMuted(context)),
            ],
          ],
        ),
      ),
    );
  }
}
