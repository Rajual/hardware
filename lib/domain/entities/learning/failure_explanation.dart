import 'package:equatable/equatable.dart';
import 'package:hardware/domain/entities/component_id.dart';

/// Causa legible de un fallo de hardware.
enum FailureCause {
  permissionDenied,
  unsupported,
  timeout,
  cancelled,
  lockedOutTemporary,
  lockedOutPermanent,
  notEnrolled,
  deviceBusy,
  io,
  unknown,
}

/// Acción sugerida al usuario ante un fallo.
enum SuggestedAction { retry, openSettings, waitAndRetry, enrollBiometrics, none }

/// Explicación estructurada de un fallo. No incluye el mensaje técnico.
class FailureExplanation extends Equatable {
  const FailureExplanation({
    required this.cause,
    required this.actions,
    this.component,
  });

  final FailureCause cause;
  final List<SuggestedAction> actions;
  final ComponentId? component;

  @override
  List<Object?> get props => [cause, actions, component];
}
