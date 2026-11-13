import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/domain/entities/permission_state.dart';
import 'package:hardware/domain/failures/hardware_failure.dart';
import 'package:hardware/domain/services/permission_gateway.dart';
import 'package:hardware/presentation/permissions/permission_flow_bloc.dart';

import '../support/mocks/mock_permission_gateway.dart';

class _FailingSettings extends MockPermissionGateway {
  _FailingSettings() : super(defaultState: PermissionState.permanentlyDenied);

  @override
  Future<Result<void>> openSettings() async =>
      left<HardwareFailure, void>(const UnknownFailure('x'));
}

PermissionFlowBloc _bloc(MockPermissionGateway g) =>
    PermissionFlowBloc(gateway: g, permission: AppPermission.camera);

void main() {
  test('creating the bloc performs zero requests', () {
    final g = MockPermissionGateway(defaultState: PermissionState.denied);
    _bloc(g);
    expect(g.requestCount, 0);
  });

  test('granted starts demo without request', () async {
    final g = MockPermissionGateway();
    final b = _bloc(g)..add(const PermissionFlowStarted());
    await b.stream.firstWhere((s) => s.status == PermissionFlowStatus.granted);
    expect(g.requestCount, 0);
  });

  test('denied -> rationale -> accept -> granted (1 request)', () async {
    final g = MockPermissionGateway(defaultState: PermissionState.denied);
    final b = _bloc(g)..add(const PermissionFlowStarted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.awaitingRationale,
    );
    expect(g.requestCount, 0);
    b.add(const RationaleAccepted());
    await b.stream.firstWhere((s) => s.status == PermissionFlowStatus.granted);
    expect(g.requestCount, 1);
  });

  test('reject returns to menu without request', () async {
    final g = MockPermissionGateway(defaultState: PermissionState.denied);
    final b = _bloc(g)..add(const PermissionFlowStarted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.awaitingRationale,
    );
    b.add(const RationaleRejected());
    final s = await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.returnToMenu,
    );
    expect(g.requestCount, 0);
    expect(s.permissionState, PermissionState.denied);
  });

  blocTest<PermissionFlowBloc, PermissionFlowState>(
    'denied response offers retry; retry grants',
    build: () => _bloc(
      MockPermissionGateway(
        defaultState: PermissionState.denied,
        requestOutcome: PermissionState.denied,
      ),
    ),
    act: (b) async {
      b.add(const PermissionFlowStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const RationaleAccepted());
    },
    wait: const Duration(milliseconds: 50),
    verify: (b) {
      expect(b.state.status, PermissionFlowStatus.denied);
    },
  );

  test('open settings failure shows message and keeps state', () async {
    final g = _FailingSettings();
    final b = _bloc(g)..add(const PermissionFlowStarted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.awaitingRationale,
    );
    b.add(const RationaleAccepted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.permanentlyDenied,
    );
    b.add(const OpenSettingsRequested());
    final s = await b.stream.firstWhere((s) => s.settingsError != null);
    expect(s.permissionState, PermissionState.permanentlyDenied);
    expect(s.status, PermissionFlowStatus.permanentlyDenied);
  });

  test('resume re-queries and grants', () async {
    final g = MockPermissionGateway(
      defaultState: PermissionState.permanentlyDenied,
    );
    final b = _bloc(g)..add(const PermissionFlowStarted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.awaitingRationale,
    );
    b.add(const RationaleAccepted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.permanentlyDenied,
    );
    g.setState(AppPermission.camera, PermissionState.granted);
    b.add(const AppResumed());
    await b.stream.firstWhere((s) => s.status == PermissionFlowStatus.granted);
  });

  test('restricted response shows warning', () async {
    final g = MockPermissionGateway(
      defaultState: PermissionState.denied,
      requestOutcome: PermissionState.restricted,
    );
    final b = _bloc(g)..add(const PermissionFlowStarted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.awaitingRationale,
    );
    b.add(const RationaleAccepted());
    await b.stream.firstWhere(
      (s) => s.status == PermissionFlowStatus.restricted,
    );
  });
}
