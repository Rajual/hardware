import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_eyebrow.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/design_system/theme/ds_typography.dart';

/// Átomo A4: Encabezado de sección accesible (`Semantics(header: true)`)
/// con soporte para etiqueta técnica superior (`eyebrow`), subtítulo y badge.
class DsSectionHeader extends StatelessWidget {
  const DsSectionHeader({
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          DsEyebrow(text: eyebrow!, showDot: true),
          const SizedBox(height: DsSpacing.xs),
        ],
        if (trailing == null)
          Semantics(
            header: true,
            child: Text(title, style: DsTypography.sectionTitle(context)),
          )
        else
          Wrap(
            spacing: DsSpacing.sm,
            runSpacing: DsSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: DsTypography.sectionTitle(context)),
              ),
              trailing!,
            ],
          ),
        if (subtitle != null) ...[
          const SizedBox(height: DsSpacing.xs),
          Text(subtitle!, style: DsTypography.bodyMuted(context)),
        ],
      ],
    );
  }
}
