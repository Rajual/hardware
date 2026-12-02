import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/biometrics/domain/biometric_capability.dart';
import 'package:hardware/features/biometrics/domain/biometric_service.dart';

/// Doble de prueba para la demo de biometría (no se usa en producción).
class MockBiometricService implements BiometricService {
  MockBiometricService({this.succeeds = true, this.failure});

  /// Resultado simulado cuando [failure] es nulo.
  bool succeeds;

  /// Si no es nulo, `authenticate` devuelve este fallo.
  HardwareFailure? failure;

  @override
  Future<Result<BiometricCapability>> queryCapability() async => right(
    const BiometricCapability(
      supported: true,
      enrolled: {BiometricKind.fingerprint},
    ),
  );

  @override
  Future<Result<bool>> authenticate({
    required String reason,
    bool biometricOnly = true,
  }) async {
    final f = failure;
    if (f != null) return left(f);
    return right(succeeds);
  }
}
