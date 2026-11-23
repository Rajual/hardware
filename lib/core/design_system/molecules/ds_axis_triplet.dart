import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/design_system/tokens/ds_typography.dart';

/// Molécula M5: Módulo triaxial (X, Y, Z) en tarjetas mecanizadas con
/// barra lateral de color por eje y lectura tabular (Stitch MOL·05).
class DsAxisTriplet extends StatelessWidget {
  const DsAxisTriplet({
    required this.x,
    required this.y,
    required this.z,
    this.unit = '',
    this.noDataPlaceholder = '--',
    super.key,
  });

  final String? x;
  final String? y;
  final String? z;
  final String unit;
  final String noDataPlaceholder;

  @override
  Widget build(BuildContext context) {
    final ds = DsSemanticColors.of(context);
    final scheme = Theme.of(context).colorScheme;

    String fmt(String axis, String? v) {
      final val = v ?? noDataPlaceholder;
      return unit.isEmpty ? '$axis: $val' : '$axis: $val $unit';
    }

    Widget axisTile(String axis, String? v, Color accent) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.md,
          vertical: DsSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: ds.highContrast ? ds.neutralBg : Colors.white,
          borderRadius: DsRadius.mdAll,
          border: Border.all(
            color: ds.subtleBorder,
            width: ds.highContrast ? 1.5 : 1.0,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.only(left: DsSpacing.sm),
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: accent, width: 3.5)),
          ),
          child: Text(
            fmt(axis, v),
            style: TextStyle(
              fontSize: kMinFontSize + 2,
              fontWeight: FontWeight.w700,
              fontFeatures: DsTypography.tabularFigures,
              color: scheme.onSurface,
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: '${fmt('X', x)}, ${fmt('Y', y)}, ${fmt('Z', z)}',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.spaceEvenly,
        spacing: DsSpacing.sm,
        runSpacing: DsSpacing.sm,
        children: [
          axisTile('X', x, scheme.primary),
          axisTile('Y', y, ds.dangerFg),
          axisTile('Z', z, ds.successFg),
        ],
      ),
    );
  }
}
