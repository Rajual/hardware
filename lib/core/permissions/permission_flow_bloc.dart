import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/permissions/permission_flow.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/permission_state.dart';

/// Textos en español del flujo de permisos.
abstract final class PermissionFlowStrings {
  static const String settingsFailed =
      'No se pudieron abrir los ajustes de la aplicación.';
}

// ---------------------------------------------------------------------------
// Eventos
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// Estado
// ---------------------------------------------------------------------------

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
