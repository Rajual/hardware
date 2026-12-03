import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';

/// Selector segmentado en contenedor redondeado con chips accesibles (mínimo 48 dp).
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
            color: ds.highContrast ? ds.neutralBg : Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: ds.highContrast ? ds.subtleBorder : const Color(0xFFE5E7EB),
              width: ds.highContrast ? 1.5 : 1.0,
            ),
          ),
          child: Wrap(
            spacing: DsSpacing.sm,
            runSpacing: DsSpacing.sm,
            alignment: WrapAlignment.spaceEvenly,
            children: [
              for (final option in options)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: DsSpacing.minTouchTarget,
                  ),
                  child: ChoiceChip(
                    showCheckmark: false,
                    backgroundColor: ds.highContrast
                        ? ds.neutralBg
                        : Colors.transparent,
                    selectedColor: scheme.primary,
                    side: BorderSide(
                      color: option == selected
                          ? scheme.primary
                          : Colors.transparent,
                    ),
                    shape: const StadiumBorder(),
                    label: Text(
                      labelOf(option),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: option == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        fontFeatures: DsTypography.tabularFigures,
                        color: option == selected
                            ? scheme.onPrimary
                            : scheme.onSurface.withValues(alpha: 0.78),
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
