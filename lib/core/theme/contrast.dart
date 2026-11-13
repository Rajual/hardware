import 'dart:math' as math;

import 'package:flutter/painting.dart';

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
