import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Molécula M3: Fila de especificación técnica clave-valor (Stitch MOL·03)
/// con divisor hairline inferior y cifras tabulares.
class DsKeyValueRow extends StatelessWidget {
  const DsKeyValueRow({
    required this.label,
    required this.value,
    this.icon,
    this.liveRegion = true,
    this.valueKey,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;
  final bool liveRegion;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    return Semantics(
      liveRegion: liveRegion,
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: DsSpacing.sm),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: ds.subtleBorder.withValues(alpha: 0.75),
              width: 1,
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: scheme.primary),
              const SizedBox(width: DsSpacing.sm),
            ],
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$label: ',
                      style: TextStyle(
                        fontSize: kMinFontSize,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface.withValues(alpha: 0.78),
                      ),
                    ),
                    TextSpan(
                      text: value,
                      style: TextStyle(
                        fontSize: kMinFontSize,
                        fontWeight: FontWeight.w600,
                        fontFeatures: DsTypography.tabularFigures,
                        color: scheme.onSurface,
                      ),
                    ),
                  ],
                ),
                key: valueKey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
