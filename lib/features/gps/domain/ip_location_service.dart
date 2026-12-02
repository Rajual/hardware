import 'package:hardware/core/foundation/hardware_failure.dart';
import 'geo_position.dart';

abstract interface class IpLocationService {
  /// Sin consentimiento no debe realizar ninguna petición.
  Future<Result<GeoPosition>> approximate({required bool userConsented});
}
