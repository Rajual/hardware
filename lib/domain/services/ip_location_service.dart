import '../entities/geo_position.dart';
import '../failures/hardware_failure.dart';

abstract interface class IpLocationService {
  /// Sin consentimiento no debe realizar ninguna petición.
  Future<Result<GeoPosition>> approximate({required bool userConsented});
}
