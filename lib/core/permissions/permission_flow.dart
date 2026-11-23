import 'package:equatable/equatable.dart';

import 'package:hardware/core/permissions/permission_state.dart';

/// Resultado del flujo de permisos Just-In-Time (Requisitos 12.2-12.8, 12.15).
class PermissionFlowOutcome extends Equatable {
  const PermissionFlowOutcome({
    required this.showRationale,
    required this.systemRequests,
    required this.startDemo,
    required this.returnToMenu,
    required this.offerRetry,
    required this.offerOpenSettings,
    required this.showWarning,
    required this.finalState,
  });

  /// Se muestra el diálogo de justificación previo.
  final bool showRationale;

  /// Número de solicitudes al sistema (0 o 1).
  final int systemRequests;

  /// Se inicia la demo (permiso concedido o no requerido).
  final bool startDemo;

  /// El usuario rechazó la justificación: se vuelve al menú.
  final bool returnToMenu;

  /// Se ofrece reintentar (denegado).
  final bool offerRetry;

  /// Se ofrece abrir ajustes (denegado permanentemente).
  final bool offerOpenSettings;

  /// Aviso de permiso restringido o limitado.
  final bool showWarning;

  /// Estado de permiso resultante.
  final PermissionState finalState;

  @override
  List<Object?> get props => [
    showRationale,
    systemRequests,
    startDemo,
    returnToMenu,
    offerRetry,
    offerOpenSettings,
    showWarning,
    finalState,
  ];
}

bool _isGrantedLike(PermissionState s) =>
    s == PermissionState.granted || s == PermissionState.notRequired;

/// Decide el flujo de permisos.
///
/// - [state]: estado consultado al abrir la demo.
/// - [userAccepts]: decisión del usuario ante el diálogo de justificación.
/// - [osResponse]: respuesta del sistema si se solicita el permiso.
PermissionFlowOutcome permissionFlow(
  PermissionState state,
  bool userAccepts,
  PermissionState osResponse,
) {
  if (_isGrantedLike(state)) {
    return PermissionFlowOutcome(
      showRationale: false,
      systemRequests: 0,
      startDemo: true,
      returnToMenu: false,
      offerRetry: false,
      offerOpenSettings: false,
      showWarning: false,
      finalState: state,
    );
  }
  if (!userAccepts) {
    return PermissionFlowOutcome(
      showRationale: true,
      systemRequests: 0,
      startDemo: false,
      returnToMenu: true,
      offerRetry: false,
      offerOpenSettings: false,
      showWarning: false,
      finalState: state,
    );
  }
  return PermissionFlowOutcome(
    showRationale: true,
    systemRequests: 1,
    startDemo: _isGrantedLike(osResponse),
    returnToMenu: false,
    offerRetry: osResponse == PermissionState.denied,
    offerOpenSettings: osResponse == PermissionState.permanentlyDenied,
    showWarning:
        osResponse == PermissionState.restricted ||
        osResponse == PermissionState.limited,
    finalState: osResponse,
  );
}
