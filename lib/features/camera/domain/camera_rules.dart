/// Límite de duración de video en segundos.
const int kVideoLimitSeconds = 60;

/// Ajusta [value] al rango [[min], [max]].
double clampZoom(double value, double min, double max) {
  final lo = min <= max ? min : max;
  final hi = min <= max ? max : min;
  if (value.isNaN) return lo;
  return value < lo ? lo : (value > hi ? hi : value);
}
