import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Átomo A3: Etiqueta técnica superior (eyebrow) en mayúsculas con espaciado
/// `0.06em` y punto de acento opcional (Stitch ATOM·03).
class DsEyebrow extends StatelessWidget {
  const DsEyebrow({
    required this.text,
    this.icon,
    this.showDot = false,
    this.color,
    this.dotColor,
    super.key,
  });

  final String text;
  final IconData? icon;
  final bool showDot;
  final Color? color;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = DsTypography.eyebrow(context, color: color);
    if (icon == null && !showDot) {
      return Text(text.toUpperCase(), style: style);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null)
          Icon(icon, size: 18, color: color ?? scheme.primary)
        else
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor ?? color ?? scheme.primary,
              shape: BoxShape.circle,
            ),
          ),
        const SizedBox(width: DsSpacing.sm),
        Flexible(child: Text(text.toUpperCase(), style: style)),
      ],
    );
  }
}
