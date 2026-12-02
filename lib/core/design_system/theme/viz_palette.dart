import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';

/// Patrón de trazo de una serie. Se usa además del color para que las series
/// se distingan sin depender solo del color (Req. 9.11, 15.5).
enum StrokePattern { solid, dashed, dotted }

/// Estilo de una serie: color y patrón de trazo.
class SeriesStyle {
  const SeriesStyle(this.color, this.pattern);

  final Color color;
  final StrokePattern pattern;
}

/// Paleta de visualización con contraste verificado con [contrastRatio].
///
/// Cada color de serie cumple [kMinContrastStandard] (tema estándar) o
/// [kMinContrastHigh] (alto contraste) contra [background].
class VizPalette {
  const VizPalette._({
    required this.background,
    required this.axis,
    required this.grid,
    required this.text,
    required this.series,
    required this.minContrast,
  });

  /// Construye la paleta para el brillo y el modo de contraste indicados.
  factory VizPalette.of(Brightness brightness, {bool highContrast = false}) {
    final dark = brightness == Brightness.dark;
    final background = dark
        ? (highContrast ? const Color(0xFF000000) : const Color(0xFF121212))
        : const Color(0xFFFFFFFF);
    final colors = dark ? _darkSeries : _lightSeries;
    const patterns = [
      StrokePattern.solid,
      StrokePattern.dashed,
      StrokePattern.dotted,
      StrokePattern.solid,
      StrokePattern.dashed,
    ];
    return VizPalette._(
      background: background,
      axis: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      grid: dark ? const Color(0xFF9E9E9E) : const Color(0xFF616161),
      text: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
      series: [
        for (var i = 0; i < colors.length; i++)
          SeriesStyle(colors[i], patterns[i % patterns.length]),
      ],
      minContrast: highContrast ? kMinContrastHigh : kMinContrastStandard,
    );
  }

  static const List<Color> _lightSeries = [
    Color(0xFF0D47A1), // azul
    Color(0xFF9B1515), // rojo
    Color(0xFF1B5E20), // verde
    Color(0xFF4A148C), // morado
    Color(0xFF7A3E00), // marrón
  ];

  static const List<Color> _darkSeries = [
    Color(0xFF90CAF9),
    Color(0xFFEF9A9A),
    Color(0xFFA5D6A7),
    Color(0xFFCE93D8),
    Color(0xFFFFCC80),
  ];

  final Color background;
  final Color axis;
  final Color grid;
  final Color text;
  final List<SeriesStyle> series;

  /// Contraste mínimo exigido a cada serie contra el fondo.
  final double minContrast;

  /// Estilo de la serie [index] (se repite cíclicamente).
  SeriesStyle styleFor(int index) => series[index % series.length];

  /// Verdadero si todas las series y el texto cumplen el contraste mínimo.
  bool get meetsContrast =>
      contrastRatio(text, background) >= minContrast &&
      series.every((s) => contrastRatio(s.color, background) >= minContrast);

  /// Paleta correspondiente al tema del [context].
  static VizPalette fromContext(BuildContext context) {
    final mq = MediaQuery.of(context);
    return VizPalette.of(
      Theme.of(context).brightness,
      highContrast: mq.highContrast,
    );
  }
}
