import 'package:equatable/equatable.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

enum PermissionFlowStatus {
  /// Sin consulta realizada todavía.
  initial,

  /// Consultando o solicitando.
  checking,

  /// Debe mostrarse el Dialogo_Justificacion.
  awaitingRationale,

  /// Permiso concedido o no requerido: iniciar la demo.
  granted,

  /// Denegado: texto y botón de reintento.
  denied,

  /// Denegado permanentemente: botón de abrir ajustes.
  permanentlyDenied,

  /// Restringido o limitado: aviso y funcionalidad parcial.
  restricted,

  /// El usuario rechazó la justificación: volver al menú.
  returnToMenu,
}

final class PermissionFlowState extends Equatable {
  const PermissionFlowState({
    this.status = PermissionFlowStatus.initial,
    this.permissionState,
    this.settingsError,
    this.systemRequests = 0,
  });

  final PermissionFlowStatus status;

  /// Último Estado_Permiso conocido (`null` antes de la primera consulta).
  final PermissionState? permissionState;

  /// Mensaje si falló abrir los ajustes (Req. 12.9).
  final String? settingsError;

  /// Solicitudes al sistema realizadas por este flujo.
  final int systemRequests;

  PermissionFlowState copyWith({
    PermissionFlowStatus? status,
    PermissionState? permissionState,
    String? settingsError,
    bool clearSettingsError = false,
    int? systemRequests,
  }) => PermissionFlowState(
    status: status ?? this.status,
    permissionState: permissionState ?? this.permissionState,
    settingsError: clearSettingsError
        ? null
        : (settingsError ?? this.settingsError),
    systemRequests: systemRequests ?? this.systemRequests,
  );

  @override
  List<Object?> get props => [
    status,
    permissionState,
    settingsError,
    systemRequests,
  ];
}
