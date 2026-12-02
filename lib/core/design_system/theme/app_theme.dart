import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';

/// Tamaño mínimo de tipografía en sp (Req. 17.8).
const double kMinFontSize = 18;

/// Par texto/fondo declarado en una paleta.
@immutable
class ColorPair {
  const ColorPair(this.name, this.foreground, this.background);

  final String name;
  final Color foreground;
  final Color background;

  double get ratio => contrastRatio(foreground, background);
}

/// Paleta de la aplicación con sus pares texto/fondo verificables.
@immutable
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.minContrast,
    required this.primary,
    required this.onPrimary,
    required this.surface,
    required this.onSurface,
    required this.secondarySurface,
    required this.onSecondarySurface,
    required this.error,
    required this.onError,
  });

  final Brightness brightness;
  final double minContrast;
  final Color primary;
  final Color onPrimary;
  final Color surface;
  final Color onSurface;
  final Color secondarySurface;
  final Color onSecondarySurface;
  final Color error;
  final Color onError;

  /// Todos los pares texto/fondo declarados (Property 29).
  List<ColorPair> get pairs => [
    ColorPair('texto/superficie', onSurface, surface),
    ColorPair(
      'texto/superficie secundaria',
      onSecondarySurface,
      secondarySurface,
    ),
    ColorPair('texto/primario', onPrimary, primary),
    ColorPair('texto/error', onError, error),
    ColorPair('primario/superficie', primary, surface),
    ColorPair('error/superficie', error, surface),
  ];

  /// Paleta estándar: contraste >= 4.5:1.
  static const AppPalette standard = AppPalette(
    brightness: Brightness.light,
    minContrast: kMinContrastStandard,
    primary: Color(0xFF0B57A4),
    onPrimary: Color(0xFFFFFFFF),
    surface: Color(0xFFF8FAFC),
    onSurface: Color(0xFF0F172A),
    secondarySurface: Color(0xFFFFFFFF),
    onSecondarySurface: Color(0xFF0F172A),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
  );

  /// Paleta de alto contraste: contraste >= 7:1.
  static const AppPalette highContrast = AppPalette(
    brightness: Brightness.dark,
    minContrast: kMinContrastHigh,
    primary: Color(0xFFFFEB3B),
    onPrimary: Color(0xFF000000),
    surface: Color(0xFF000000),
    onSurface: Color(0xFFFFFFFF),
    secondarySurface: Color(0xFF1A1A1A),
    onSecondarySurface: Color(0xFFFFFFFF),
    error: Color(0xFFFF8A80),
    onError: Color(0xFF000000),
  );
}

/// Temas de la aplicación.
abstract final class AppTheme {
  static ThemeData get standard => _build(AppPalette.standard);

  static ThemeData get highContrast => _build(AppPalette.highContrast);

  static ThemeData forMode({required bool highContrast}) =>
      highContrast ? AppTheme.highContrast : standard;

  static TextTheme _textTheme(AppPalette p) {
    TextStyle s(double size, FontWeight w) => TextStyle(
      fontSize: size < kMinFontSize ? kMinFontSize : size,
      fontWeight: w,
      color: p.onSurface,
    );
    return TextTheme(
      displayLarge: s(57, FontWeight.w400),
      displayMedium: s(45, FontWeight.w400),
      displaySmall: s(36, FontWeight.w400),
      headlineLarge: s(32, FontWeight.w600),
      headlineMedium: s(28, FontWeight.w600),
      headlineSmall: s(24, FontWeight.w600),
      titleLarge: s(22, FontWeight.w600),
      titleMedium: s(20, FontWeight.w600),
      titleSmall: s(18, FontWeight.w600),
      bodyLarge: s(20, FontWeight.w400),
      bodyMedium: s(18, FontWeight.w400),
      bodySmall: s(18, FontWeight.w400),
      labelLarge: s(18, FontWeight.w600),
      labelMedium: s(18, FontWeight.w500),
      labelSmall: s(18, FontWeight.w500),
    );
  }

  static ThemeData _build(AppPalette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.primary,
      onSecondary: p.onPrimary,
      error: p.error,
      onError: p.onError,
      surface: p.surface,
      onSurface: p.onSurface,
    );
    final border = p.minContrast >= kMinContrastHigh
        ? BorderSide(color: p.onSurface, width: 2)
        : const BorderSide(color: Color(0xFFE2E8F0), width: 1);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.surface,
      textTheme: _textTheme(p),
      cardTheme: CardThemeData(
        color: p.secondarySurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: border,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.surface,
        foregroundColor: p.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: p.onSurface,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.minContrast >= kMinContrastHigh
            ? p.onSurface
            : const Color(0xFFE2E8F0),
        thickness: 1,
        space: 1,
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontSize: kMinFontSize),
        ).copyWith(side: focusRingSide(p.onSurface)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontSize: kMinFontSize),
        ).copyWith(side: focusRingSide(p.onSurface)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontSize: kMinFontSize),
        ).copyWith(side: focusRingSide(p.onSurface, base: p.primary)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(fontSize: kMinFontSize),
        ).copyWith(side: focusRingSide(p.onSurface)),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
        ).copyWith(side: focusRingSide(p.onSurface)),
      ),
      focusColor: p.primary,
      extensions: [
        p.minContrast >= kMinContrastHigh
            ? DsSemanticColors.highContrastPalette
            : DsSemanticColors.standard,
      ],
    );
  }
}

/// Grosor del indicador de foco (Req. 18.9).
const double kFocusRingWidth = 3;

/// Borde de un botón que se vuelve un anillo visible de [ring] al recibir el
/// foco del teclado (Req. 18.9). Sin foco usa [base] si se indica.
WidgetStateProperty<BorderSide?> focusRingSide(Color ring, {Color? base}) =>
    WidgetStateProperty.resolveWith<BorderSide?>((states) {
      if (states.contains(WidgetState.focused)) {
        return BorderSide(color: ring, width: kFocusRingWidth);
      }
      return base == null ? null : BorderSide(color: base);
    });

/// Textos en español del control de alto contraste.
abstract final class ThemeStrings {
  static const String highContrastLabel = 'Alto contraste';
  static const String highContrastHint =
      'Activa una paleta con mayor contraste entre texto y fondo';
}

/// Estado de alto contraste, conservado durante la sesión (Req. 17.10).
///
/// Al notificar, los widgets que lo escuchan se reconstruyen en el siguiente
/// fotograma, muy por debajo del plazo de 500 ms. Es solo en memoria: se
/// conserva mientras viva el proceso y se descarta al cerrar la sesión.
class HighContrastController extends ValueNotifier<bool> {
  HighContrastController({bool initial = false}) : super(initial);

  bool get enabled => value;

  void setEnabled(bool enabled) => value = enabled;

  void toggle() => value = !value;

  /// Tema actual según el modo seleccionado.
  ThemeData get theme => AppTheme.forMode(highContrast: value);
}

/// Relación de contraste mínima para el tema estándar (Req. 18.5).
const double kMinContrastStandard = 4.5;

/// Relación de contraste mínima para el tema de alto contraste (Req. 17.9).
const double kMinContrastHigh = 7.0;

/// Luminancia relativa WCAG de [color], en el rango [0, 1].
double relativeLuminance(Color color) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

/// Relación de contraste WCAG entre [a] y [b], en el rango [1, 21].
double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final lighter = math.max(la, lb);
  final darker = math.min(la, lb);
  return (lighter + 0.05) / (darker + 0.05);
}
