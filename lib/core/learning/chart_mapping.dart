import 'dart:math' as math;

import 'package:hardware/core/sensor_stream/sensor_display.dart';

/// Normaliza [value] a una fracción en [0, 1] dentro del rango [min, max]
/// (Req. 8.9, 9.4).
///
/// Es monótona no decreciente y recorta los valores fuera de rango. Si el
/// rango no es válido (no finito o `min >= max`) o [value] no es finito,
/// devuelve 0.
double valueToFraction(double value, double min, double max) {
  if (!value.isFinite || !min.isFinite || !max.isFinite || min >= max) {
    return 0;
  }
  return ((value - min) / (max - min)).clamp(0.0, 1.0);
}

/// Desplazamiento de la burbuja del nivel como fracción del radio (Req. 9.1).
///
/// Reutiliza [indicatorOffset] con radio unitario y añade un recorte circular:
/// la magnitud resultante es menor o igual que 1 y la dirección del vector de
/// entrada se conserva. Si [range] no es positivo o es no finito, devuelve el
/// centro.
IndicatorOffset bubbleRadiusFraction(double x, double y, double range) {
  final raw = indicatorOffset(x, y, range, 1);
  final magnitude = math.sqrt(raw.dx * raw.dx + raw.dy * raw.dy);
  if (magnitude <= 1) return raw;
  return IndicatorOffset(raw.dx / magnitude, raw.dy / magnitude);
}
