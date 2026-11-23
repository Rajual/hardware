import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Átomo A6: Barra de progreso lineal de precisión (Stitch ATOM·06)
/// con canal `#F1F5F9`, borde hairline `#E2E8F0` y porcentaje tabular.
class DsProgressBar extends StatelessWidget {
  const DsProgressBar({
    this.value,
    this.label,
    this.valueText,
    this.semanticsLabel,
    this.minHeight = 8,
    this.barKey,
    this.valueKey,
    this.valueColor,
    super.key,
  });

  /// Valor entre `0.0` y `1.0`, o `null` para modo indeterminado.
  final double? value;
  final String? label;
  final String? valueText;
  final String? semanticsLabel;
  final double minHeight;
  final Key? barKey;
  final Key? valueKey;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final activeColor = valueColor ?? scheme.primary;
    final clamped = value?.clamp(0.0, 1.0);
    final pct = clamped != null ? '${(clamped * 100).round()}%' : null;
    final bar = Container(
      decoration: BoxDecoration(
        borderRadius: DsRadius.pillAll,
        border: Border.all(
          color: ds.subtleBorder,
          width: ds.highContrast ? 1.5 : 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: DsRadius.pillAll,
        child: LinearProgressIndicator(
          key: barKey,
          value: clamped,
          minHeight: minHeight,
          backgroundColor: ds.neutralBg,
          color: activeColor,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null || valueText != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (label != null)
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: activeColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          label!,
                          style: const TextStyle(
                            fontSize: kMinFontSize,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (valueText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: ds.neutralBg,
                    borderRadius: DsRadius.smAll,
                    border: Border.all(color: ds.subtleBorder),
                  ),
                  child: Text(
                    valueText!,
                    key: valueKey,
                    style: TextStyle(
                      fontSize: kMinFontSize,
                      fontWeight: FontWeight.w700,
                      fontFeatures: DsTypography.tabularFigures,
                      color: activeColor,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: DsSpacing.sm),
        ],
        Semantics(
          container: true,
          label: semanticsLabel ?? label,
          value: valueText ?? pct,
          child: ExcludeSemantics(child: bar),
        ),
      ],
    );
  }
}
