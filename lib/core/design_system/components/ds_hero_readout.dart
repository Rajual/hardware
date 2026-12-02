import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_badge.dart';
import 'package:hardware/core/design_system/components/ds_eyebrow.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';

/// Molécula M4: Indicador maestro central de instrumentación (Stitch MOL·04)
/// con cifra tabular protagonista, unidad y badge de estado.
class DsHeroReadout extends StatelessWidget {
  const DsHeroReadout({
    required this.value,
    this.unit,
    this.label,
    this.badgeText,
    this.badgeTone = DsTone.info,
    this.semanticsLabel,
    this.valueKey,
    super.key,
  });

  final String value;
  final String? unit;
  final String? label;
  final String? badgeText;
  final DsTone badgeTone;
  final String? semanticsLabel;
  final Key? valueKey;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final display = unit == null || unit!.isEmpty ? value : '$value $unit';
    return Semantics(
      liveRegion: true,
      label: semanticsLabel ?? (label != null ? '$label: $display' : display),
      excludeSemantics: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(DsSpacing.lg),
        decoration: BoxDecoration(
          color: ds.highContrast ? ds.neutralBg : const Color(0xFFF8FAFC),
          borderRadius: DsRadius.lgAll,
          border: Border.all(
            color: ds.subtleBorder,
            width: ds.highContrast ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              DsEyebrow(text: label!, showDot: true),
              const SizedBox(height: DsSpacing.xs),
            ],
            Text(
              display,
              key: valueKey,
              textAlign: TextAlign.center,
              style: DsTypography.heroValue(context),
            ),
            if (badgeText != null) ...[
              const SizedBox(height: DsSpacing.sm),
              DsBadge(label: badgeText!, tone: badgeTone, showDot: true),
            ],
          ],
        ),
      ),
    );
  }
}
