import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/platform/guard.dart';
import 'package:hardware/core/sensor_stream/validators.dart';
import 'package:hardware/features/gps/domain/accuracy_level.dart';

import '../domain/geo_position.dart';
import '../domain/gps_service.dart';

/// Tiempo máximo para obtener una posición (Req. 5.3).
const Duration kGpsTimeout = Duration(seconds: 15);

/// Implementación de [GpsService] sobre `geolocator`.
///
/// Nunca propaga excepciones: todo se traduce a [HardwareFailure].
class RealGpsService implements GpsService {
  const RealGpsService();

  @override
  Future<Result<LocationServiceStatus>> status() => guard(() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    return enabled
        ? LocationServiceStatus.enabled
        : LocationServiceStatus.disabled;
  });

  @override
  Future<Result<GeoPosition>> currentPosition(AccuracyLevel accuracy) async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: _toAccuracy(accuracy),
          timeLimit: kGpsTimeout,
        ),
      ).timeout(kGpsTimeout);
      return _toResult(position);
    } on Object catch (e) {
      return left(_mapError(e));
    }
  }

  @override
  Stream<Result<GeoPosition>> track({
    required AccuracyLevel accuracy,
    required int distanceFilterMeters,
  }) {
    final stream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: _toAccuracy(accuracy),
        distanceFilter: clampDistanceFilter(distanceFilterMeters),
      ),
    );
    return stream
        .map<Result<GeoPosition>>(_toResult)
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stack, sink) =>
                sink.add(left(_mapError(error))),
          ),
        );
  }

  @override
  Future<Result<void>> openLocationSettings() => guard<void>(() async {
    final opened = await Geolocator.openLocationSettings();
    if (!opened) {
      throw const UnsupportedFailure(
        'No se pudieron abrir los ajustes de ubicación',
      );
    }
  });

  static LocationAccuracy _toAccuracy(AccuracyLevel level) => switch (level) {
    AccuracyLevel.low => LocationAccuracy.low,
    AccuracyLevel.medium => LocationAccuracy.medium,
    AccuracyLevel.high => LocationAccuracy.best,
  };

  static Result<GeoPosition> _toResult(Position p) {
    if (!validateCoordinates(p.latitude, p.longitude)) {
      return left(const UnknownFailure('Coordenadas fuera de rango'));
    }
    return right(
      GeoPosition(
        latitude: p.latitude,
        longitude: p.longitude,
        altitude: p.altitude,
        speed: p.speed,
        accuracy: p.accuracy,
        source: PositionSource.gps,
      ),
    );
  }

  static HardwareFailure _mapError(Object error) {
    if (error is PermissionDeniedException ||
        error is PermissionRequestInProgressException) {
      return const PermissionFailure('Permiso de ubicación denegado');
    }
    if (error is LocationServiceDisabledException) {
      return const UnsupportedFailure('El servicio de ubicación está apagado');
    }
    if (error is TimeoutException) {
      return const TimeoutFailure('No se obtuvo la posición en 15 segundos');
    }
    return mapExceptionToFailure(error);
  }
}
