import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/gps/domain/accuracy_level.dart';

import 'geo_position.dart';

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
