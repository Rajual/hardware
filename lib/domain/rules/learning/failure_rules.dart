import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/domain/entities/learning/failure_explanation.dart';
import 'package:hardware/domain/failures/hardware_failure.dart';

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
