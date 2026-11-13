import '../entities/biometric_capability.dart';
import '../failures/hardware_failure.dart';

abstract interface class BiometricService {
  Future<Result<BiometricCapability>> queryCapability();

  /// Devuelve solo un `bool` o un fallo; nunca datos biométricos.
  Future<Result<bool>> authenticate({
    required String reason,
    bool biometricOnly = true,
  });
}
