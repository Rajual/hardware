import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';

/// Estilos tipográficos semánticos del sistema de diseño "Instrumental Nativo".
///
/// Todos respetan el mínimo accesible `kMinFontSize` (18 sp) e incorporan
/// `FontFeature.tabularFigures()` para lecturas de telemetría sin saltos.
abstract final class DsTypography {
  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle eyebrow(BuildContext context, {Color? color}) {
    final scheme = Theme.of(context).colorScheme;
    return TextStyle(
      fontSize: kMinFontSize,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.9,
      color: color ?? scheme.onSurface.withValues(alpha: 0.68),
    );
  }

  static TextStyle sectionTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: kMinFontSize + 2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ) ??
        const TextStyle(
          fontSize: kMinFontSize + 2,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        );
  }

  static TextStyle cardTitle(BuildContext context) {
    return Theme.of(context).textTheme.titleMedium?.copyWith(
          fontSize: kMinFontSize + 2,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
        ) ??
        const TextStyle(
          fontSize: kMinFontSize + 2,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.15,
        );
  }

  static TextStyle body(BuildContext context) => TextStyle(
    fontSize: kMinFontSize,
    height: 1.45,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle bodyMuted(BuildContext context) => TextStyle(
    fontSize: kMinFontSize,
    height: 1.45,
    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.78),
  );

  static TextStyle heroValue(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.displaySmall?.copyWith(
          fontSize: kMinFontSize + 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontFeatures: tabularFigures,
          color: color,
        ) ??
        TextStyle(
          fontSize: kMinFontSize + 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
          fontFeatures: tabularFigures,
          color: color,
        );
  }

  static TextStyle statValue(BuildContext context, {Color? color}) {
    return Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: kMinFontSize + 4,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          fontFeatures: tabularFigures,
          color: color,
        ) ??
        TextStyle(
          fontSize: kMinFontSize + 4,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
          fontFeatures: tabularFigures,
          color: color,
        );
  }

  static TextStyle badge({required Color color}) => TextStyle(
    fontSize: kMinFontSize,
    fontWeight: FontWeight.w600,
    fontFeatures: tabularFigures,
    color: color,
  );

  static TextStyle monoCode({required Color color}) => TextStyle(
    fontSize: kMinFontSize,
    fontFamily: 'monospace',
    fontFeatures: tabularFigures,
    color: color,
  );
}
