import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

/// Traduce un [HardwareFailure] a una explicación estructurada.
///
/// El mensaje del fallo no se incluye en el resultado.
FailureExplanation explainFailure(
  HardwareFailure failure, {
  ComponentId? component,
}) {
  final (cause, actions) = switch (failure) {
    PermissionFailure() => (
      FailureCause.permissionDenied,
      [SuggestedAction.retry, SuggestedAction.openSettings],
    ),
    UnsupportedFailure() => (
      FailureCause.unsupported,
      [SuggestedAction.none],
    ),
    TimeoutFailure() => (FailureCause.timeout, [SuggestedAction.retry]),
    CancelledFailure() => (FailureCause.cancelled, [SuggestedAction.retry]),
    LockedOutFailure(permanent: true) => (
      FailureCause.lockedOutPermanent,
      [SuggestedAction.openSettings],
    ),
    LockedOutFailure() => (
      FailureCause.lockedOutTemporary,
      [SuggestedAction.waitAndRetry],
    ),
    NotEnrolledFailure() => (
      FailureCause.notEnrolled,
      [SuggestedAction.enrollBiometrics, SuggestedAction.openSettings],
    ),
    DeviceBusyFailure() => (
      FailureCause.deviceBusy,
      [SuggestedAction.waitAndRetry],
    ),
    IoFailure() => (FailureCause.io, [SuggestedAction.retry]),
    UnknownFailure() => (FailureCause.unknown, [SuggestedAction.retry]),
  };
  return FailureExplanation(
    cause: cause,
    actions: List.unmodifiable(actions),
    component: component,
  );
}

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
