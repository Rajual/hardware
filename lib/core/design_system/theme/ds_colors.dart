import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';

/// Variantes semánticas compartidas por badges, banners e íconos.
enum DsTone { success, danger, warning, info, neutral }

/// Par de colores fondo/texto y borde hairline para un tono semántico.
@immutable
class DsToneColors {
  const DsToneColors({
    required this.background,
    required this.foreground,
    this.border,
  });

  final Color background;
  final Color foreground;
  final Color? border;
}

/// Extensión de tema con tokens semánticos "Instrumental Nativo" (Stitch)
/// verificados WCAG AA (≥ 4.5:1) y AAA en alto contraste (≥ 7:1).
@immutable
class DsSemanticColors extends ThemeExtension<DsSemanticColors> {
  const DsSemanticColors({
    required this.highContrast,
    required this.successBg,
    required this.successFg,
    required this.successBorder,
    required this.dangerBg,
    required this.dangerFg,
    required this.dangerBorder,
    required this.warningBg,
    required this.warningFg,
    required this.warningBorder,
    required this.infoBg,
    required this.infoFg,
    required this.infoBorder,
    required this.neutralBg,
    required this.neutralFg,
    required this.neutralBorder,
    required this.codeSurface,
    required this.onCodeSurface,
    required this.codeBorder,
    required this.subtleBorder,
  });

  final bool highContrast;
  final Color successBg;
  final Color successFg;
  final Color successBorder;
  final Color dangerBg;
  final Color dangerFg;
  final Color dangerBorder;
  final Color warningBg;
  final Color warningFg;
  final Color warningBorder;
  final Color infoBg;
  final Color infoFg;
  final Color infoBorder;
  final Color neutralBg;
  final Color neutralFg;
  final Color neutralBorder;
  final Color codeSurface;
  final Color onCodeSurface;
  final Color codeBorder;
  final Color subtleBorder;

  /// Paleta semántica estándar "Instrumental Nativo" (contraste ≥ 4.5:1).
  static const DsSemanticColors standard = DsSemanticColors(
    highContrast: false,
    successBg: Color(0xFFCCFBF1),
    successFg: Color(0xFF0F5149),
    successBorder: Color(0xFF99F6E4),
    dangerBg: Color(0xFFFEE2E2),
    dangerFg: Color(0xFF991B1B),
    dangerBorder: Color(0xFFFECACA),
    warningBg: Color(0xFFFEF3C7),
    warningFg: Color(0xFF92400E),
    warningBorder: Color(0xFFFDE68A),
    infoBg: Color(0xFFDBEAFE),
    infoFg: Color(0xFF1E40AF),
    infoBorder: Color(0xFFBFDBFE),
    neutralBg: Color(0xFFF1F5F9),
    neutralFg: Color(0xFF334155),
    neutralBorder: Color(0xFFE2E8F0),
    codeSurface: Color(0xFF0F172A),
    onCodeSurface: Color(0xFFE2E8F0),
    codeBorder: Color(0xFF1E293B),
    subtleBorder: Color(0xFFE2E8F0),
  );

  /// Paleta semántica de alto contraste (contraste ≥ 7:1 en todos los pares).
  static const DsSemanticColors highContrastPalette = DsSemanticColors(
    highContrast: true,
    successBg: Color(0xFF000000),
    successFg: Color(0xFF69F0AE),
    successBorder: Color(0xFF69F0AE),
    dangerBg: Color(0xFF000000),
    dangerFg: Color(0xFFFF8A80),
    dangerBorder: Color(0xFFFF8A80),
    warningBg: Color(0xFF000000),
    warningFg: Color(0xFFFFEB3B),
    warningBorder: Color(0xFFFFEB3B),
    infoBg: Color(0xFF000000),
    infoFg: Color(0xFF80D8FF),
    infoBorder: Color(0xFF80D8FF),
    neutralBg: Color(0xFF1A1A1A),
    neutralFg: Color(0xFFFFFFFF),
    neutralBorder: Color(0xFFFFFFFF),
    codeSurface: Color(0xFF1A1A1A),
    onCodeSurface: Color(0xFFFFFFFF),
    codeBorder: Color(0xFFFFFFFF),
    subtleBorder: Color(0xFFFFFFFF),
  );

  /// Obtiene los colores del tema actual, con respaldo seguro si no se registró.
  static DsSemanticColors of(BuildContext context) {
    final ext = Theme.of(context).extension<DsSemanticColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark
        ? highContrastPalette
        : standard;
  }

  /// Resuelve fondo, texto y borde hairline para un [DsTone].
  DsToneColors forTone(DsTone tone) => switch (tone) {
    DsTone.success => DsToneColors(
      background: successBg,
      foreground: successFg,
      border: successBorder,
    ),
    DsTone.danger => DsToneColors(
      background: dangerBg,
      foreground: dangerFg,
      border: dangerBorder,
    ),
    DsTone.warning => DsToneColors(
      background: warningBg,
      foreground: warningFg,
      border: warningBorder,
    ),
    DsTone.info => DsToneColors(
      background: infoBg,
      foreground: infoFg,
      border: infoBorder,
    ),
    DsTone.neutral => DsToneColors(
      background: neutralBg,
      foreground: neutralFg,
      border: neutralBorder,
    ),
  };

  /// Pares texto/fondo sujetos a verificación automática de contraste WCAG.
  Map<String, (Color fg, Color bg)> get contrastPairs => {
    'success': (successFg, successBg),
    'danger': (dangerFg, dangerBg),
    'warning': (warningFg, warningBg),
    'info': (infoFg, infoBg),
    'neutral': (neutralFg, neutralBg),
    'code': (onCodeSurface, codeSurface),
  };

  /// Ratio mínimo exigido según el modo (4.5:1 estándar, 7:1 alto contraste).
  double get minRequiredContrast =>
      highContrast ? kMinContrastHigh : kMinContrastStandard;

  /// Verdadero si todos los pares texto/fondo cumplen [minRequiredContrast].
  bool get meetsContrast => contrastPairs.values.every(
    (p) => contrastRatio(p.$1, p.$2) >= minRequiredContrast,
  );

  @override
  DsSemanticColors copyWith({
    bool? highContrast,
    Color? successBg,
    Color? successFg,
    Color? successBorder,
    Color? dangerBg,
    Color? dangerFg,
    Color? dangerBorder,
    Color? warningBg,
    Color? warningFg,
    Color? warningBorder,
    Color? infoBg,
    Color? infoFg,
    Color? infoBorder,
    Color? neutralBg,
    Color? neutralFg,
    Color? neutralBorder,
    Color? codeSurface,
    Color? onCodeSurface,
    Color? codeBorder,
    Color? subtleBorder,
  }) {
    return DsSemanticColors(
      highContrast: highContrast ?? this.highContrast,
      successBg: successBg ?? this.successBg,
      successFg: successFg ?? this.successFg,
      successBorder: successBorder ?? this.successBorder,
      dangerBg: dangerBg ?? this.dangerBg,
      dangerFg: dangerFg ?? this.dangerFg,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      warningBg: warningBg ?? this.warningBg,
      warningFg: warningFg ?? this.warningFg,
      warningBorder: warningBorder ?? this.warningBorder,
      infoBg: infoBg ?? this.infoBg,
      infoFg: infoFg ?? this.infoFg,
      infoBorder: infoBorder ?? this.infoBorder,
      neutralBg: neutralBg ?? this.neutralBg,
      neutralFg: neutralFg ?? this.neutralFg,
      neutralBorder: neutralBorder ?? this.neutralBorder,
      codeSurface: codeSurface ?? this.codeSurface,
      onCodeSurface: onCodeSurface ?? this.onCodeSurface,
      codeBorder: codeBorder ?? this.codeBorder,
      subtleBorder: subtleBorder ?? this.subtleBorder,
    );
  }

  @override
  DsSemanticColors lerp(ThemeExtension<DsSemanticColors>? other, double t) {
    if (other is! DsSemanticColors) return this;
    return DsSemanticColors(
      highContrast: t < 0.5 ? highContrast : other.highContrast,
      successBg: Color.lerp(successBg, other.successBg, t)!,
      successFg: Color.lerp(successFg, other.successFg, t)!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      dangerFg: Color.lerp(dangerFg, other.dangerFg, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      warningBg: Color.lerp(warningBg, other.warningBg, t)!,
      warningFg: Color.lerp(warningFg, other.warningFg, t)!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      infoBg: Color.lerp(infoBg, other.infoBg, t)!,
      infoFg: Color.lerp(infoFg, other.infoFg, t)!,
      infoBorder: Color.lerp(infoBorder, other.infoBorder, t)!,
      neutralBg: Color.lerp(neutralBg, other.neutralBg, t)!,
      neutralFg: Color.lerp(neutralFg, other.neutralFg, t)!,
      neutralBorder: Color.lerp(neutralBorder, other.neutralBorder, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      onCodeSurface: Color.lerp(onCodeSurface, other.onCodeSurface, t)!,
      codeBorder: Color.lerp(codeBorder, other.codeBorder, t)!,
      subtleBorder: Color.lerp(subtleBorder, other.subtleBorder, t)!,
    );
  }
}
