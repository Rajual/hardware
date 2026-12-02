import 'package:flutter/services.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:local_auth/local_auth.dart';

/// Mapea un código de error de `local_auth` a un fallo tipado (Property 7).
///
/// Función pura y total: todo código produce exactamente un [HardwareFailure].
HardwareFailure mapLocalAuthCode(LocalAuthExceptionCode code) {
  switch (code) {
    case LocalAuthExceptionCode.noBiometricsEnrolled:
    case LocalAuthExceptionCode.noCredentialsSet:
      return const NotEnrolledFailure(
        'No hay biometría inscrita en el dispositivo.',
      );
    case LocalAuthExceptionCode.temporaryLockout:
      return const LockedOutFailure(
        'Bloqueo temporal por demasiados intentos. Intenta más tarde.',
        permanent: false,
      );
    case LocalAuthExceptionCode.biometricLockout:
      return const LockedOutFailure(
        'Biometría bloqueada. Desbloquea el dispositivo con tu PIN o patrón.',
        permanent: true,
      );
    case LocalAuthExceptionCode.userCanceled:
    case LocalAuthExceptionCode.systemCanceled:
    case LocalAuthExceptionCode.userRequestedFallback:
      return const CancelledFailure('La autenticación fue cancelada.');
    case LocalAuthExceptionCode.timeout:
      return const TimeoutFailure('Se agotó el tiempo de autenticación.');
    case LocalAuthExceptionCode.noBiometricHardware:
      return const UnsupportedFailure(
        'El dispositivo no tiene hardware biométrico.',
      );
    case LocalAuthExceptionCode.authInProgress:
    case LocalAuthExceptionCode.uiUnavailable:
    case LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable:
      return const DeviceBusyFailure(
        'El sensor biométrico no está disponible en este momento.',
      );
    case LocalAuthExceptionCode.deviceError:
      return const IoFailure('Error del dispositivo durante la autenticación.');
    case LocalAuthExceptionCode.unknownError:
      return const UnknownFailure('Error desconocido de autenticación.');
  }
}

/// Mapea cualquier excepción lanzada por el plugin a un [HardwareFailure].
HardwareFailure mapBiometricError(Object error) {
  if (error is LocalAuthException) return mapLocalAuthCode(error.code);
  if (error is MissingPluginException) {
    return const UnsupportedFailure(
      'Biometría no disponible en esta plataforma.',
    );
  }
  return const UnknownFailure('Error desconocido de autenticación.');
}
