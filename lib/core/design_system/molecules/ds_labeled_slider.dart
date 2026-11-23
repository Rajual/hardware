import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Molécula M8: Control deslizable de precisión con etiqueta y píldora de
/// valor tabular (Stitch MOL·08).
class DsLabeledSlider extends StatelessWidget {
  const DsLabeledSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.valueText,
    required this.onChanged,
    this.divisions,
    this.sliderKey,
    this.semanticFormatter,
    super.key,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final String valueText;
  final ValueChanged<double>? onChanged;
  final int? divisions;
  final Key? sliderKey;
  final String Function(double)? semanticFormatter;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final enabled = max > min && onChanged != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: DsSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: ds.infoBg,
                borderRadius: DsRadius.pillAll,
                border: Border.all(color: ds.infoBorder),
              ),
              child: Text(
                valueText,
                style: TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: FontWeight.w700,
                  fontFeatures: DsTypography.tabularFigures,
                  color: ds.infoFg,
                ),
              ),
            ),
          ],
        ),
        Slider(
          key: sliderKey,
          value: value.clamp(min, max > min ? max : min + 1),
          min: min,
          max: max > min ? max : min + 1,
          divisions: divisions,
          label: valueText,
          semanticFormatterCallback: semanticFormatter,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}
