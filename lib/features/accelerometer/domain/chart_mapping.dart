import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Desplazamiento 2D independiente de Flutter (dominio puro del acelerómetro).
class IndicatorOffset extends Equatable {
  const IndicatorOffset(this.dx, this.dy);

  final double dx;
  final double dy;

  @override
  List<Object?> get props => [dx, dy];
}

/// Desplazamiento proporcional y limitado del indicador (Req. 4.3).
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

/// Normaliza [value] a una fracción en [0, 1] dentro del rango [min, max].
double valueToFraction(double value, double min, double max) {
  if (!value.isFinite || !min.isFinite || !max.isFinite || min >= max) {
    return 0;
  }
  return ((value - min) / (max - min)).clamp(0.0, 1.0);
}

/// Desplazamiento de la burbuja del nivel como fracción del radio (Req. 9.1).
IndicatorOffset bubbleRadiusFraction(double x, double y, double range) {
  final raw = indicatorOffset(x, y, range, 1);
  final magnitude = math.sqrt(raw.dx * raw.dx + raw.dy * raw.dy);
  if (magnitude <= 1) return raw;
  return IndicatorOffset(raw.dx / magnitude, raw.dy / magnitude);
}
