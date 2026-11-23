import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Desplazamiento 2D independiente de Flutter (dominio puro).
class IndicatorOffset extends Equatable {
  const IndicatorOffset(this.dx, this.dy);

  final double dx;
  final double dy;

  @override
  List<Object?> get props => [dx, dy];
}

/// Formatea un valor de eje con exactamente dos decimales (Req. 4.2, 7.3).
///
/// Valores no finitos se muestran como `0.00`; `-0.00` se normaliza a `0.00`.
String formatAxis(double value) {
  if (!value.isFinite) return '0.00';
  final text = value.toStringAsFixed(2);
  return text == '-0.00' ? '0.00' : text;
}

/// Desplazamiento proporcional y limitado del indicador (Req. 4.3).
///
/// [range] es el valor de eje que corresponde al borde; [radius] es el radio
/// del área del indicador. Si [range] o [radius] no son positivos, devuelve
/// el centro.
IndicatorOffset indicatorOffset(
  double x,
  double y,
  double range,
  double radius,
) {
  if (!range.isFinite || !radius.isFinite || range <= 0 || radius <= 0) {
    return const IndicatorOffset(0, 0);
  }
  double scale(double v) {
    if (v.isNaN) return 0;
    return (v / range).clamp(-1.0, 1.0) * radius;
  }

  return IndicatorOffset(scale(x), scale(y));
}

/// Orientación de la brújula en grados enteros 0–359 (Req. 7.4).
///
/// 0° = +X, crece hacia +Y. Entradas no finitas devuelven 0.
int compassDegrees(double x, double y) {
  if (!x.isFinite || !y.isFinite) return 0;
  final degrees = math.atan2(y, x) * 180 / math.pi;
  final rounded = degrees.round() % 360;
  return rounded < 0 ? rounded + 360 : rounded;
}
