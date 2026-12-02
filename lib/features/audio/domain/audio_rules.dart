/// Límite de duración de audio en segundos (Req. 9.6).
const int kAudioLimitSeconds = 300;

/// Umbrales acústicos de referencia (dB).
const double kAudioQuietDb = 40;
const double kAudioLoudDb = 70;

/// Normaliza el nivel de audio a [-160, 0] dB con un decimal (Req. 9.1).
double normalizeDb(double value) {
  if (value.isNaN) return -160;
  final clamped = value < -160 ? -160.0 : (value > 0 ? 0.0 : value);
  final rounded = (clamped * 10).round() / 10;
  return rounded == 0 ? 0.0 : rounded;
}
