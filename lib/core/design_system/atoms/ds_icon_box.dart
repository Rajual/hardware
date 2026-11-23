import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';

/// Átomo A2: Contenedor cuadrado mecanizado (10px radius, 1px hairline border)
/// para simbología de hardware nativo y sensores físicos (Stitch ATOM·02).
class DsIconBox extends StatelessWidget {
  const DsIconBox({
    required this.icon,
    this.tone,
    this.muted = false,
    this.size = 44,
    this.iconSize = 24,
    super.key,
  });

  final IconData icon;
  final DsTone? tone;
  final bool muted;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final Color bg;
    final Color fg;
    final Color borderColor;

    if (tone != null) {
      final t = ds.forTone(tone!);
      bg = t.background;
      fg = t.foreground;
      borderColor = t.border ?? ds.subtleBorder;
    } else if (muted) {
      bg = ds.neutralBg;
      fg = scheme.onSurface.withValues(alpha: 0.6);
      borderColor = ds.neutralBorder;
    } else {
      bg = ds.highContrast ? ds.neutralBg : const Color(0xFFEFF6FF);
      fg = scheme.primary;
      borderColor = ds.infoBorder;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: DsRadius.mdAll,
        border: Border.all(
          color: borderColor,
          width: ds.highContrast ? 1.5 : 1.0,
        ),
      ),
      child: Icon(icon, color: fg, size: iconSize),
    );
  }
}
