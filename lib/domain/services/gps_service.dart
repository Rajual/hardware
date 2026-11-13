import '../entities/accuracy_level.dart';
import '../entities/geo_position.dart';
import '../failures/hardware_failure.dart';

/// Estado del servicio de ubicación del dispositivo.
enum LocationServiceStatus { enabled, disabled, unsupported }

abstract interface class GpsService {
  Future<Result<LocationServiceStatus>> status();
  Future<Result<GeoPosition>> currentPosition(AccuracyLevel accuracy);
  Stream<Result<GeoPosition>> track({
    required AccuracyLevel accuracy,
    required int distanceFilterMeters,
  });
  Future<Result<void>> openLocationSettings();
}
