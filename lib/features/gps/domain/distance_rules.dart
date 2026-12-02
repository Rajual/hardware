import 'dart:math' as math;

import 'package:hardware/core/sensor/challenge_engine.dart';

/// Constantes geodésicas y de filtrado del módulo GPS.
const double kWalkTargetMeters = 20;
const double kMaxFixAccuracyMeters = 30;
const double kGpsDistanceFilterMeters = 5;
const int kTrailMaxPoints = 200;

/// Radio medio terrestre en metros, usado por haversine.
const double kEarthRadiusMeters = 6371008.8;

/// Indica si [latitude] y [longitude] son una coordenada válida.
bool isValidCoordinate(double latitude, double longitude) =>
    latitude.isFinite &&
    longitude.isFinite &&
    latitude >= -90 &&
    latitude <= 90 &&
    longitude >= -180 &&
    longitude <= 180;

/// Distancia en metros entre dos coordenadas con la fórmula de haversine
/// (Req. 3.1, 3.2).
///
/// Es simétrica y devuelve 0 para coordenadas iguales. Si alguna coordenada
/// no es válida devuelve 0.
double haversineMeters(double lat1, double lon1, double lat2, double lon2) {
  if (!isValidCoordinate(lat1, lon1) || !isValidCoordinate(lat2, lon2)) {
    return 0;
  }
  if (lat1 == lat2 && lon1 == lon2) return 0;
  final phi1 = lat1 * math.pi / 180;
  final phi2 = lat2 * math.pi / 180;
  final dPhi = (lat2 - lat1) * math.pi / 180;
  final dLambda = (lon2 - lon1) * math.pi / 180;
  final sinPhi = math.sin(dPhi / 2);
  final sinLambda = math.sin(dLambda / 2);
  final a =
      sinPhi * sinPhi + math.cos(phi1) * math.cos(phi2) * sinLambda * sinLambda;
  final c = 2 * math.asin(math.sqrt(a.clamp(0.0, 1.0)));
  return kEarthRadiusMeters * c;
}

/// Observación derivada de un fix de GPS. No contiene coordenadas
/// (Req. 3.8, 17.1): solo el incremento en metros y la precisión.
class FixObservation {
  const FixObservation({
    required this.distanceStepMeters,
    required this.accuracyMeters,
  });

  /// Incremento de distancia respecto de la última posición válida.
  final double distanceStepMeters;

  /// Precisión horizontal del fix en metros.
  final double accuracyMeters;
}

/// Acumula la distancia recorrida filtrando por precisión (Req. 3.3, 3.4,
/// 3.8).
///
/// La última posición válida se guarda solo en memoria del proceso, en campos
/// privados. El estado público es únicamente el total y el conteo de
/// descartes.
class DistanceAccumulator {
  double? _lastLat;
  double? _lastLon;
  double _totalMeters = 0;
  int _discarded = 0;

  /// Distancia acumulada en metros; nunca decrece salvo en [reset].
  double get totalMeters => _totalMeters;

  /// Cantidad de fixes descartados por precisión o datos no válidos.
  int get discardedCount => _discarded;

  /// Procesa un fix y devuelve la observación derivada sin coordenadas.
  ///
  /// Un fix con precisión mayor que [kMaxFixAccuracyMeters], no finita o con
  /// coordenadas inválidas se descarta: el incremento devuelto es 0 y el total
  /// no cambia.
  FixObservation add({
    required double latitude,
    required double longitude,
    required double accuracyMeters,
  }) {
    final valid =
        isValidCoordinate(latitude, longitude) &&
        accuracyMeters.isFinite &&
        accuracyMeters >= 0 &&
        accuracyMeters <= kMaxFixAccuracyMeters;
    if (!valid) {
      _discarded++;
      return FixObservation(
        distanceStepMeters: 0,
        accuracyMeters: accuracyMeters,
      );
    }
    var step = 0.0;
    final lastLat = _lastLat;
    final lastLon = _lastLon;
    if (lastLat != null && lastLon != null) {
      step = haversineMeters(lastLat, lastLon, latitude, longitude);
      _totalMeters += step;
    }
    _lastLat = latitude;
    _lastLon = longitude;
    return FixObservation(
      distanceStepMeters: step,
      accuracyMeters: accuracyMeters,
    );
  }

  /// Descarta la posición guardada y el total.
  void reset() {
    _lastLat = null;
    _lastLon = null;
    _totalMeters = 0;
    _discarded = 0;
  }
}

/// Detector del paso "caminar 20 metros" (Req. 3.5).
///
/// Suma los incrementos de observaciones con precisión aceptable y completa
/// el paso cuando el total alcanza [targetMeters].
class WalkDetector implements StepDetector<FixObservation> {
  const WalkDetector({
    this.targetMeters = kWalkTargetMeters,
    this.totalMeters = 0,
  });

  final double targetMeters;

  /// Distancia acumulada por este detector.
  final double totalMeters;

  @override
  StepAdvance<FixObservation> advance(FixObservation observation, DateTime at) {
    final step = observation.distanceStepMeters;
    final accuracy = observation.accuracyMeters;
    final usable =
        step.isFinite &&
        step > 0 &&
        accuracy.isFinite &&
        accuracy >= 0 &&
        accuracy <= kMaxFixAccuracyMeters;
    final total = usable ? totalMeters + step : totalMeters;
    final next = WalkDetector(targetMeters: targetMeters, totalMeters: total);
    final progress = targetMeters > 0
        ? (total / targetMeters).clamp(0.0, 1.0)
        : 1.0;
    return StepAdvance<FixObservation>(
      next: next,
      progress: progress,
      done: total >= targetMeters,
    );
  }

  @override
  StepDetector<FixObservation> reset() =>
      WalkDetector(targetMeters: targetMeters);
}

