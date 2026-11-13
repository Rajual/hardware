import '../failures/hardware_failure.dart';

abstract interface class ProximityService {
  /// `true` si hay un objeto cercano.
  Stream<Result<bool>> watch();
}
