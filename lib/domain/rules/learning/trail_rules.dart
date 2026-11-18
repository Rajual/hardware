import 'dart:math' as math;

import 'package:hardware/domain/rules/learning/distance_rules.dart';
import 'package:hardware/domain/rules/learning/learning_constants.dart';

/// Punto del rastro en metros relativos al origen: [x] al este, [y] al norte.
class TrailPoint {
  const TrailPoint(this.x, this.y);

  final double x;
  final double y;

  @override
  bool operator ==(Object other) =>
      other is TrailPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);
}

/// Proyecta una coordenada a metros relativos a un origen (Req. 9.5, 9.7).
///
/// Usa una proyección equirectangular local con la latitud media, adecuada
/// para distancias cortas (error menor al 1 % por debajo de 1 km).
TrailPoint projectToMeters({
  required double latitude,
  required double longitude,
  required double originLatitude,
  required double originLongitude,
}) {
  final dLat = latitude - originLatitude;
  var dLon = longitude - originLongitude;
  if (dLon > 180) dLon -= 360;
  if (dLon < -180) dLon += 360;
  final meanLat = (latitude + originLatitude) / 2 * math.pi / 180;
  final x = kEarthRadiusMeters * dLon * math.pi / 180 * math.cos(meanLat);
  final y = kEarthRadiusMeters * dLat * math.pi / 180;
  return TrailPoint(x, y);
}

/// Rastro relativo de la sesión (Req. 9.5, 9.7, 17.3).
///
/// El primer punto válido es el origen (0, 0) y se conservan como máximo
/// [maxPoints] puntos, los más recientes. El origen en coordenadas absolutas
/// se guarda solo en campos privados en memoria; el estado público contiene
/// únicamente metros relativos.
class RelativeTrail {
  RelativeTrail({this.maxPoints = kTrailMaxPoints});

  final int maxPoints;
  final List<TrailPoint> _points = <TrailPoint>[];
  double? _originLat;
  double? _originLon;

  /// Puntos del rastro en metros relativos al origen, del más antiguo al más
  /// reciente.
  List<TrailPoint> get points => List<TrailPoint>.unmodifiable(_points);

  int get length => _points.length;

  bool get isEmpty => _points.isEmpty;

  /// Añade un fix. Devuelve `false` si se descarta por coordenadas no válidas
  /// o precisión peor que [kMaxFixAccuracyMeters].
  bool add({
    required double latitude,
    required double longitude,
    required double accuracyMeters,
  }) {
    if (!isValidCoordinate(latitude, longitude) ||
        !accuracyMeters.isFinite ||
        accuracyMeters < 0 ||
        accuracyMeters > kMaxFixAccuracyMeters) {
      return false;
    }
    final originLat = _originLat;
    final originLon = _originLon;
    if (originLat == null || originLon == null) {
      _originLat = latitude;
      _originLon = longitude;
      _points.add(const TrailPoint(0, 0));
      return true;
    }
    _points.add(
      projectToMeters(
        latitude: latitude,
        longitude: longitude,
        originLatitude: originLat,
        originLongitude: originLon,
      ),
    );
    if (_points.length > maxPoints) {
      _points.removeRange(0, _points.length - maxPoints);
    }
    return true;
  }

  /// Borra puntos y origen.
  void clear() {
    _points.clear();
    _originLat = null;
    _originLon = null;
  }
}
