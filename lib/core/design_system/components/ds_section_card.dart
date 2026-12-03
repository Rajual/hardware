import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_eyebrow.dart';
import 'package:hardware/core/design_system/components/ds_section_header.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';

/// Tarjeta contenedora minimalista con cabecera, divisor opcional y pie.
class DsSectionCard extends StatelessWidget {
  const DsSectionCard({
    required this.child,
    this.eyebrow,
    this.eyebrowIcon,
    this.title,
    this.subtitle,
    this.trailing,
    this.footer,
    this.margin,
    this.padding = DsSpacing.cardPadding,
    super.key,
  });

  final Widget child;
  final String? eyebrow;
  final IconData? eyebrowIcon;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? footer;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hasHeader = eyebrow != null || title != null;
    return Card(
      margin: margin,
      elevation: 0,
      color: ds.highContrast ? scheme.surfaceContainerHighest : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: ds.highContrast ? ds.subtleBorder : const Color(0xFFE5E7EB),
        ),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (eyebrow != null) ...[
              DsEyebrow(
                text: eyebrow!,
                icon: eyebrowIcon,
                showDot: eyebrowIcon == null,
              ),
              const SizedBox(height: DsSpacing.xs + 2),
            ],
            if (title != null) ...[
              DsSectionHeader(
                title: title!,
                subtitle: subtitle,
                trailing: trailing,
              ),
            ],
            if (hasHeader) ...[
              const SizedBox(height: DsSpacing.sm + 2),
              Divider(
                height: 1,
                thickness: 1,
                color: ds.subtleBorder.withValues(alpha: 0.75),
              ),
              const SizedBox(height: DsSpacing.md),
            ],
            child,
            if (footer != null) ...[
              const SizedBox(height: DsSpacing.md),
              Divider(
                height: 1,
                thickness: 1,
                color: ds.subtleBorder.withValues(alpha: 0.75),
              ),
              const SizedBox(height: DsSpacing.sm + 2),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
