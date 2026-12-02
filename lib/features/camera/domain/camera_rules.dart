/// Límite de duración de video en segundos (Req. 6.6).
const int kVideoLimitSeconds = 60;

/// Ajusta [value] al rango [[min], [max]] (Req. 6.8).
double clampZoom(double value, double min, double max) {
  final lo = min <= max ? min : max;
  final hi = min <= max ? max : min;
  if (value.isNaN) return lo;
  return value < lo ? lo : (value > hi ? hi : value);
}
