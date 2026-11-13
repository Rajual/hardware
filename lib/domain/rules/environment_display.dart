/// Presión en hPa con exactamente un decimal (Req. 7.5).
///
/// Valores no finitos se muestran como `0.0`.
String formatHectopascals(double value) {
  if (!value.isFinite) return '0.0';
  final text = value.toStringAsFixed(1);
  return text == '-0.0' ? '0.0' : text;
}

/// Iluminancia en lux, redondeada a entero (Req. 7.6).
String formatLux(double value) {
  if (!value.isFinite || value < 0) return '0';
  return value.round().toString();
}
