import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

import 'permission_flow_event.dart';
import 'permission_flow_state.dart';

export 'permission_flow_event.dart';
export 'permission_flow_state.dart';

/// Textos en español del flujo de permisos.
abstract final class PermissionFlowStrings {
  static const String settingsFailed =
      'No se pudieron abrir los ajustes de la aplicación.';
}


// ---------------------------------------------------------------------------
// Bloc
// ---------------------------------------------------------------------------

/// Flujo de permisos Just-In-Time (Req. 12.2-12.11).
///
/// No solicita nada al crearse: solo [PermissionFlowStarted] consulta el
/// estado y únicamente [RationaleAccepted] o [RetryRequested] solicitan al
/// sistema operativo.
class PermissionFlowBloc
    extends Bloc<PermissionFlowEvent, PermissionFlowState> {
  PermissionFlowBloc({
    required PermissionGateway gateway,
    required AppPermission permission,
  }) : _gateway = gateway,
       _permission = permission,
       super(const PermissionFlowState()) {
    on<PermissionFlowStarted>(_onStarted);
    on<RationaleAccepted>(_onAccepted);
    on<RationaleRejected>(_onRejected);
    on<RetryRequested>(_onRetry);
    on<OpenSettingsRequested>(_onOpenSettings);
    on<AppResumed>(_onResumed);
  }

  final PermissionGateway _gateway;
  final AppPermission _permission;

  AppPermission get permission => _permission;

  Future<void> _onStarted(
    PermissionFlowStarted event,
    Emitter<PermissionFlowState> emit,
  ) async {
    emit(state.copyWith(status: PermissionFlowStatus.checking));
    final current = await _gateway.status(_permission);
    final outcome = permissionFlow(current, true, current);
    if (outcome.startDemo) {
      emit(
        state.copyWith(
          status: PermissionFlowStatus.granted,
          permissionState: current,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: PermissionFlowStatus.awaitingRationale,
          permissionState: current,
        ),
      );
    }
  }

  Future<void> _onAccepted(
    RationaleAccepted event,
    Emitter<PermissionFlowState> emit,
  ) async {
    if (state.status != PermissionFlowStatus.awaitingRationale) return;
    await _request(emit);
  }

  Future<void> _onRetry(
    RetryRequested event,
    Emitter<PermissionFlowState> emit,
  ) async {
    if (state.status != PermissionFlowStatus.denied) return;
    await _request(emit);
  }

  Future<void> _request(Emitter<PermissionFlowState> emit) async {
    final previous = state.permissionState ?? PermissionState.denied;
    emit(
      state.copyWith(
        status: PermissionFlowStatus.checking,
        clearSettingsError: true,
      ),
    );
    final response = await _gateway.request(_permission);
    final outcome = permissionFlow(previous, true, response);
    emit(_fromOutcome(outcome, requested: outcome.systemRequests));
  }

  void _onRejected(RationaleRejected event, Emitter<PermissionFlowState> emit) {
    if (state.status != PermissionFlowStatus.awaitingRationale) return;
    final previous = state.permissionState ?? PermissionState.denied;
    final outcome = permissionFlow(previous, false, previous);
    if (outcome.returnToMenu) {
      emit(state.copyWith(status: PermissionFlowStatus.returnToMenu));
    }
  }

  Future<void> _onOpenSettings(
    OpenSettingsRequested event,
    Emitter<PermissionFlowState> emit,
  ) async {
    final result = await _gateway.openSettings();
    result.fold(
      (_) => emit(
        state.copyWith(settingsError: PermissionFlowStrings.settingsFailed),
      ),
      (_) => emit(state.copyWith(clearSettingsError: true)),
    );
  }

  Future<void> _onResumed(
    AppResumed event,
    Emitter<PermissionFlowState> emit,
  ) async {
    // Solo tiene sentido tras haber consultado el permiso y mientras no se
    // esté esperando la justificación o se haya vuelto al menú.
    switch (state.status) {
      case PermissionFlowStatus.initial:
      case PermissionFlowStatus.checking:
      case PermissionFlowStatus.awaitingRationale:
      case PermissionFlowStatus.returnToMenu:
        return;
      case PermissionFlowStatus.granted:
      case PermissionFlowStatus.denied:
      case PermissionFlowStatus.permanentlyDenied:
      case PermissionFlowStatus.restricted:
        break;
    }
    final current = await _gateway.status(_permission);
    if (current == state.permissionState && state.settingsError == null) {
      return;
    }
    // Re-consulta sin solicitar: se reutiliza la regla con respuesta = estado.
    final outcome = permissionFlow(current, true, current);
    emit(_fromOutcome(outcome, requested: 0));
  }

  PermissionFlowState _fromOutcome(
    PermissionFlowOutcome outcome, {
    required int requested,
  }) {
    final PermissionFlowStatus status;
    if (outcome.startDemo) {
      status = PermissionFlowStatus.granted;
    } else if (outcome.offerOpenSettings) {
      status = PermissionFlowStatus.permanentlyDenied;
    } else if (outcome.showWarning) {
      status = PermissionFlowStatus.restricted;
    } else {
      status = PermissionFlowStatus.denied;
    }
    return state.copyWith(
      status: status,
      permissionState: outcome.finalState,
      clearSettingsError: true,
      systemRequests: state.systemRequests + requested,
    );
  }
}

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
