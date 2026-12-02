import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_section_card.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';

/// Organismo O3: Panel estructurado para telemetría en vivo (métricas,
/// filas clave-valor, barras de progreso y notas diagnósticas).
class DsTelemetryPanel extends StatelessWidget {
  const DsTelemetryPanel({
    required this.children,
    this.title,
    this.subtitle,
    this.trailing,
    this.footer,
    super.key,
  });

  final List<Widget> children;
  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return DsSectionCard(
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      footer: footer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: DsSpacing.sm),
            children[i],
          ],
        ],
      ),
    );
  }
}
