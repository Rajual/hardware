import 'package:equatable/equatable.dart';

import '../../../../domain/entities/biometric_capability.dart';
import '../../../../domain/failures/hardware_failure.dart';

/// Estados inmutables de la demo de biometría.
sealed class BiometricState extends Equatable {
  const BiometricState();

  @override
  List<Object?> get props => [];
}

final class BiometricLoading extends BiometricState {
  const BiometricLoading();
}

/// Capacidad consultada. [lockout] no es nulo mientras la biometría esté
/// bloqueada (temporal o permanente).
final class BiometricReady extends BiometricState {
  const BiometricReady(this.capability, {this.lockout});

  final BiometricCapability capability;
  final LockedOutFailure? lockout;

  /// Sin biometría inscrita: se ofrece la alternativa con PIN/patrón.
  bool get noneEnrolled => capability.enrolled.isEmpty;

  /// El botón biométrico se deshabilita mientras dure el bloqueo.
  bool get canAuthenticate => lockout == null;

  @override
  List<Object?> get props => [capability, lockout];
}

final class BiometricAuthenticating extends BiometricState {
  const BiometricAuthenticating();
}

/// Solo el resultado booleano y un mensaje opcional; nunca datos biométricos.
final class BiometricResult extends BiometricState {
  const BiometricResult({required this.success, this.message});

  final bool success;
  final String? message;

  @override
  List<Object?> get props => [success, message];
}

final class BiometricFailureState extends BiometricState {
  const BiometricFailureState(this.failure);

  final HardwareFailure failure;

  @override
  List<Object?> get props => [failure];
}
