import 'package:fpdart/fpdart.dart';

import 'package:hardware/core/feature/hardware_failure.dart';

/// Valor máximo admitido para Fibonacci con `uint64`/`int64` (Req. 11.6).
const int kFibMaxInput = 90;

/// Límite de duración de video en segundos (Req. 6.6).
const int kVideoLimitSeconds = 60;

/// Límite de duración de audio en segundos (Req. 9.6).
const int kAudioLimitSeconds = 300;

/// Ajusta [value] al rango [[min], [max]] (Req. 6.8).
///
/// Si `min > max` se intercambian. NaN devuelve [min].
double clampZoom(double value, double min, double max) {
  final lo = min <= max ? min : max;
  final hi = min <= max ? max : min;
  if (value.isNaN) return lo;
  return value < lo ? lo : (value > hi ? hi : value);
}

/// Ajusta el filtro de distancia a un entero en [0, 1000] (Req. 5.5).
int clampDistanceFilter(int meters) =>
    meters < 0 ? 0 : (meters > 1000 ? 1000 : meters);

/// `true` si `-90 ≤ lat ≤ 90` y `-180 ≤ lon ≤ 180` (Req. 5.2).
bool validateCoordinates(double lat, double lon) =>
    lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180;

/// `true` si `min ≤ text.length ≤ max` (Req. 8.12, 10.4, 10.5).
bool validateLength(String text, int min, int max) =>
    text.length >= min && text.length <= max;

final RegExp _digitsOnly = RegExp(r'^[0-9]+$');

/// Valida la entrada de Fibonacci: entero en [0, 90] (Req. 11.6, 11.7).
///
/// Devuelve `Left` con un fallo tipado si no es un entero válido.
Either<HardwareFailure, int> validateFibInput(String input) {
  final text = input.trim();
  if (!_digitsOnly.hasMatch(text)) {
    return const Left(UnknownFailure('Introduce un entero entre 0 y 90.'));
  }
  final value = int.tryParse(text);
  if (value == null || value > kFibMaxInput) {
    return const Left(UnknownFailure('El valor debe estar entre 0 y 90.'));
  }
  return Right(value);
}

/// Normaliza el nivel de audio a [-160, 0] dB con un decimal (Req. 9.1).
double normalizeDb(double value) {
  if (value.isNaN) return -160;
  final clamped = value < -160 ? -160.0 : (value > 0 ? 0.0 : value);
  final rounded = (clamped * 10).round() / 10;
  return rounded == 0 ? 0.0 : rounded;
}

/// Normaliza el nivel de batería a un entero en [0, 100] (Req. 10.1).
int normalizeBattery(int value) => value < 0 ? 0 : (value > 100 ? 100 : value);

/// `true` si la grabación debe detenerse: [elapsed] ≥ [limit] (Req. 6.6, 9.6).
bool shouldStopRecording(Duration elapsed, Duration limit) => elapsed >= limit;
