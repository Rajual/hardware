import 'package:fpdart/fpdart.dart';
import 'package:hardware/domain/entities/permission_state.dart';
import 'package:hardware/domain/failures/hardware_failure.dart';
import 'package:hardware/domain/services/permission_gateway.dart';

/// Doble de prueba configurable para `PermissionGateway` (no se usa en
/// producción).
class MockPermissionGateway implements PermissionGateway {
  MockPermissionGateway({
    Map<AppPermission, PermissionState>? initial,
    this.defaultState = PermissionState.granted,
    this.requestOutcome = PermissionState.granted,
  }) : _states = {...?initial};

  /// Estado devuelto para permisos sin valor explícito.
  final PermissionState defaultState;

  /// Resultado de `request` cuando el estado actual es `denied`.
  final PermissionState requestOutcome;

  final Map<AppPermission, PermissionState> _states;

  int requestCount = 0;
  int openSettingsCount = 0;

  void setState(AppPermission p, PermissionState state) => _states[p] = state;

  @override
  Future<PermissionState> status(AppPermission p) async =>
      _states[p] ?? defaultState;

  @override
  Future<PermissionState> request(AppPermission p) async {
    requestCount++;
    final current = _states[p] ?? defaultState;
    if (current != PermissionState.denied) return current;
    _states[p] = requestOutcome;
    return requestOutcome;
  }

  @override
  Future<Result<void>> openSettings() async {
    openSettingsCount++;
    return right<HardwareFailure, void>(null);
  }
}
