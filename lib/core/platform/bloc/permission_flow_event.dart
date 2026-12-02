import 'package:equatable/equatable.dart';

sealed class PermissionFlowEvent extends Equatable {
  const PermissionFlowEvent();

  @override
  List<Object?> get props => [];
}

/// La demo se abre: consulta el estado (nunca solicita al sistema).
final class PermissionFlowStarted extends PermissionFlowEvent {
  const PermissionFlowStarted();
}

/// El usuario acepta el Dialogo_Justificacion.
final class RationaleAccepted extends PermissionFlowEvent {
  const RationaleAccepted();
}

/// El usuario rechaza el Dialogo_Justificacion.
final class RationaleRejected extends PermissionFlowEvent {
  const RationaleRejected();
}

/// Botón "volver a solicitar" (estado denegado).
final class RetryRequested extends PermissionFlowEvent {
  const RetryRequested();
}

/// Botón "abrir ajustes" (denegado permanentemente).
final class OpenSettingsRequested extends PermissionFlowEvent {
  const OpenSettingsRequested();
}

/// La app volvió a primer plano: se vuelve a consultar el estado.
final class AppResumed extends PermissionFlowEvent {
  const AppResumed();
}
