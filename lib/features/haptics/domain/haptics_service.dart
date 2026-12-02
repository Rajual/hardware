import 'package:hardware/core/foundation/hardware_failure.dart';

enum HapticPattern { light, medium, heavy, success, error }

/// Respuestas hápticas del sistema (`HapticFeedback`) (Req. 9.7).
enum HapticFeedbackKind { vibrate, mediumImpact, selectionClick }

/// Duración mínima/máxima de la vibración configurable en ms (Req. 9.9).
const int kHapticMinDurationMs = 50;
const int kHapticMaxDurationMs = 2000;

/// Número máximo de segmentos del patrón de vibración (Req. 9.9).
const int kHapticMaxPatternSegments = 10;

/// Ajusta [ms] a [kHapticMinDurationMs, kHapticMaxDurationMs].
int clampHapticDuration(int ms) => ms < kHapticMinDurationMs
    ? kHapticMinDurationMs
    : (ms > kHapticMaxDurationMs ? kHapticMaxDurationMs : ms);

/// Limita el patrón a [kHapticMaxPatternSegments] y ajusta cada segmento.
List<int> normalizeHapticPattern(List<int> segments) => segments
    .take(kHapticMaxPatternSegments)
    .map(clampHapticDuration)
    .toList(growable: false);

abstract interface class HapticsService {
  Future<Result<bool>> hasVibrator();
  Future<Result<void>> vibrate(HapticPattern pattern);

  /// Ejecuta la respuesta háptica del sistema indicada (Req. 9.7, 9.8).
  Future<Result<void>> feedback(HapticFeedbackKind kind);

  /// Vibra [milliseconds] ms, ajustado a [50, 2000] (Req. 9.9).
  Future<Result<void>> vibrateFor(int milliseconds);

  /// Vibra con un patrón de duraciones en ms (máximo 10 segmentos, cada uno
  /// ajustado a [50, 2000]) (Req. 9.9).
  Future<Result<void>> vibratePattern(List<int> segmentsMs);

  Future<Result<void>> cancel();
}
