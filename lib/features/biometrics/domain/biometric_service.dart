import 'package:hardware/core/foundation/hardware_failure.dart';
import 'biometric_capability.dart';

abstract interface class BiometricService {
  Future<Result<BiometricCapability>> queryCapability();

  /// Devuelve solo un `bool` o un fallo; nunca datos biométricos.
  Future<Result<bool>> authenticate({
    required String reason,
    bool biometricOnly = true,
  });
}
