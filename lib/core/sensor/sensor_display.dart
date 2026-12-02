/// Utilidades compartidas de presentación y validación de sensores.
library;

/// Formatea un valor de eje con exactamente dos decimales (Req. 4.2, 7.3).
///
/// Valores no finitos se muestran como `0.00`; `-0.00` se normaliza a `0.00`.
String formatAxis(double value) {
  if (!value.isFinite) return '0.00';
  final text = value.toStringAsFixed(2);
  return text == '-0.00' ? '0.00' : text;
}

/// Intervalo de muestreo en milisegundos (compartido por 5+ sensores).
enum SamplingRate {
  game(20),
  ui(66),
  normal(200);

  const SamplingRate(this.milliseconds);

  final int milliseconds;
}

/// `true` si `min <= text.length <= max` (compartido por `nfc` y `storage`).
bool validateLength(String text, int min, int max) =>
    text.length >= min && text.length <= max;

/// `true` si la grabación debe detenerse: [elapsed] >= [limit]
/// (compartido por `camera` y `audio`).
bool shouldStopRecording(Duration elapsed, Duration limit) => elapsed >= limit;
