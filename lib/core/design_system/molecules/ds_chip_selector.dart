import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Molécula M7: Selector segmentado en canal `#F1F5F9` con pestaña activa
/// `#FFFFFF` y borde Cobalto (Stitch MOL·07) usando `ChoiceChip` ≥ 48 dp.
class DsChipSelector<T> extends StatelessWidget {
  const DsChipSelector({
    required this.options,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.label,
    super.key,
  });

  final List<T> options;
  final T selected;
  final String Function(T option) labelOf;
  final ValueChanged<T> onSelected;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              fontSize: kMinFontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: DsSpacing.sm),
        ],
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: ds.neutralBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: ds.subtleBorder,
              width: ds.highContrast ? 1.5 : 1.0,
            ),
          ),
          child: Wrap(
            spacing: DsSpacing.sm,
            runSpacing: DsSpacing.sm,
            children: [
              for (final option in options)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: DsSpacing.minTouchTarget,
                  ),
                  child: ChoiceChip(
                    backgroundColor: ds.neutralBg,
                    selectedColor: ds.highContrast
                        ? scheme.primary
                        : Colors.white,
                    side: BorderSide(
                      color: option == selected
                          ? scheme.primary
                          : ds.subtleBorder,
                      width: option == selected ? 1.5 : 1.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: DsRadius.mdAll,
                    ),
                    label: Text(
                      labelOf(option),
                      style: TextStyle(
                        fontSize: kMinFontSize,
                        fontWeight: option == selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontFeatures: DsTypography.tabularFigures,
                        color: option == selected
                            ? (ds.highContrast
                                  ? scheme.onPrimary
                                  : scheme.primary)
                            : scheme.onSurface,
                      ),
                    ),
                    selected: option == selected,
                    onSelected: (_) => onSelected(option),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
