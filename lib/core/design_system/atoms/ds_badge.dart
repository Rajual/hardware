import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Átomo A1: Píldora semántica de estado ("Instrumental Nativo" Stitch)
/// con borde hairline de 1px, cifras tabulares y punto indicador opcional.
class DsBadge extends StatelessWidget {
  const DsBadge({
    required this.label,
    this.tone = DsTone.neutral,
    this.icon,
    this.showDot = false,
    super.key,
  });

  final String label;
  final DsTone tone;
  final IconData? icon;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final colors = ds.forTone(tone);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: DsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        border: colors.border != null
            ? Border.all(
                color: colors.border!,
                width: ds.highContrast ? 1.5 : 1.0,
              )
            : null,
        borderRadius: DsRadius.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: colors.foreground),
            const SizedBox(width: 6),
          ] else if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: colors.foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: DsTypography.badge(color: colors.foreground),
            ),
          ),
        ],
      ),
    );
  }
}
