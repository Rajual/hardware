import 'package:fpdart/fpdart.dart';
import 'package:local_auth/local_auth.dart';

import '../../domain/entities/biometric_capability.dart';
import '../../domain/failures/hardware_failure.dart';
import '../../domain/services/biometric_service.dart';
import 'biometric_error_mapper.dart';

/// Implementación sobre `local_auth`. Solo expone `bool` o fallo tipado;
/// nunca datos biométricos ni excepciones.
class RealBiometricService implements BiometricService {
  RealBiometricService({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<Result<BiometricCapability>> queryCapability() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      final types = canCheck
          ? await _auth.getAvailableBiometrics()
          : const <BiometricType>[];
      final enrolled = types.map(_toKind).toSet();
      return right(
        BiometricCapability(
          supported: supported || canCheck,
          enrolled: enrolled,
        ),
      );
    } on Object catch (e) {
      return left(mapBiometricError(e));
    }
  }

  @override
  Future<Result<bool>> authenticate({
    required String reason,
    bool biometricOnly = true,
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
      );
      return right(ok);
    } on Object catch (e) {
      return left(mapBiometricError(e));
    }
  }

  BiometricKind _toKind(BiometricType type) => switch (type) {
    BiometricType.face => BiometricKind.face,
    BiometricType.fingerprint => BiometricKind.fingerprint,
    BiometricType.iris => BiometricKind.iris,
    BiometricType.strong => BiometricKind.strong,
    BiometricType.weak => BiometricKind.weak,
  };
}
