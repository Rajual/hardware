/// Categorías de iluminancia ambiental.
enum LightCategory { dark, indoor, bright }

/// Iluminancia en lux, redondeada a entero.
String formatLux(double value) {
  if (!value.isFinite || value < 0) return '0';
  return value.round().toString();
}

/// Umbrales fotométricos del sensor de luz ambiental (lux).
const double kDarkLuxThreshold = 10;
const double kBrightLuxThreshold = 1000;

/// Clasifica una iluminancia en lux.
///
/// Devuelve `null` (lectura inválida) cuando [lux] es negativa o no finita.
/// Menos de [kDarkLuxThreshold] es oscuro; desde ese valor y por debajo de
/// [kBrightLuxThreshold] es interior; desde [kBrightLuxThreshold] es intensa.
LightCategory? classifyLux(double lux) {
  if (!lux.isFinite || lux < 0) return null;
  if (lux < kDarkLuxThreshold) return LightCategory.dark;
  if (lux < kBrightLuxThreshold) return LightCategory.indoor;
  return LightCategory.bright;
}
