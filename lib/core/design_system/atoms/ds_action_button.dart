import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';

/// 5 variantes visuales del botón táctil [DsActionButton] (Stitch ATOM·05).
enum DsButtonVariant { primary, secondary, tonal, destructive, ghost }

/// Átomo A5: Botón accesible con altura mínima 48 dp, radio de 14 dp,
/// tipografía ≥ 18 sp y 5 variantes "Instrumental Nativo".
class DsActionButton extends StatelessWidget {
  const DsActionButton({
    required this.label,
    required this.onPressed,
    this.variant = DsButtonVariant.primary,
    this.icon,
    this.loading = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    final effectivePressed = loading ? null : onPressed;
    final shape = RoundedRectangleBorder(borderRadius: DsRadius.lgAll);
    final textWidget = Text(
      label,
      style: const TextStyle(
        fontSize: kMinFontSize,
        fontWeight: FontWeight.w600,
      ),
    );
    final leadingIcon = loading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : (icon != null ? Icon(icon, size: 20) : null);

    final Widget button = switch (variant) {
      DsButtonVariant.primary => leadingIcon != null
          ? FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                shape: shape,
              ),
              onPressed: effectivePressed,
              icon: leadingIcon,
              label: textWidget,
            )
          : FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                shape: shape,
              ),
              onPressed: effectivePressed,
              child: textWidget,
            ),
      DsButtonVariant.secondary => leadingIcon != null
          ? OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                backgroundColor: ds.highContrast ? null : Colors.white,
                foregroundColor: scheme.onSurface,
                side: BorderSide(
                  color: ds.subtleBorder,
                  width: ds.highContrast ? 1.5 : 1.0,
                ),
                shape: shape,
              ),
              onPressed: effectivePressed,
              icon: leadingIcon,
              label: textWidget,
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                backgroundColor: ds.highContrast ? null : Colors.white,
                foregroundColor: scheme.onSurface,
                side: BorderSide(
                  color: ds.subtleBorder,
                  width: ds.highContrast ? 1.5 : 1.0,
                ),
                shape: shape,
              ),
              onPressed: effectivePressed,
              child: textWidget,
            ),
      DsButtonVariant.tonal => leadingIcon != null
          ? FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                backgroundColor: ds.infoBg,
                foregroundColor: ds.infoFg,
                side: BorderSide(
                  color: ds.infoBorder,
                  width: ds.highContrast ? 1.5 : 1.0,
                ),
                shape: shape,
              ),
              onPressed: effectivePressed,
              icon: leadingIcon,
              label: textWidget,
            )
          : FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                backgroundColor: ds.infoBg,
                foregroundColor: ds.infoFg,
                side: BorderSide(
                  color: ds.infoBorder,
                  width: ds.highContrast ? 1.5 : 1.0,
                ),
                shape: shape,
              ),
              onPressed: effectivePressed,
              child: textWidget,
            ),
      DsButtonVariant.destructive => leadingIcon != null
          ? OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error, width: 1.2),
                shape: shape,
              ),
              onPressed: effectivePressed,
              icon: leadingIcon,
              label: textWidget,
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                foregroundColor: scheme.error,
                side: BorderSide(color: scheme.error, width: 1.2),
                shape: shape,
              ),
              onPressed: effectivePressed,
              child: textWidget,
            ),
      DsButtonVariant.ghost => leadingIcon != null
          ? TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                shape: shape,
              ),
              onPressed: effectivePressed,
              icon: leadingIcon,
              label: textWidget,
            )
          : TextButton(
              style: TextButton.styleFrom(
                minimumSize: DsSpacing.minButtonSize,
                shape: shape,
              ),
              onPressed: effectivePressed,
              child: textWidget,
            ),
    };

    if (expand) {
      return SizedBox(width: double.infinity, child: button);
    }
    return button;
  }
}
