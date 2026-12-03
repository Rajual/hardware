import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/proximity/domain/proximity_sample.dart';
import 'package:hardware/features/proximity/domain/proximity_service.dart';
import 'package:hardware/features/proximity/presentation/bloc/proximity_bloc.dart';
import 'package:hardware/features/proximity/presentation/view/proximity_view.dart';

class _FakeProximityService implements ProximityService {
  final _controller = StreamController<Result<ProximitySample>>.broadcast();

  @override
  Stream<Result<bool>> watch() =>
      _controller.stream.map((r) => r.map((s) => s.near));

  @override
  Stream<Result<ProximitySample>> watchDetailed() => _controller.stream;

  void emitNear(bool near) {
    _controller.add(right(ProximitySample(near: near)));
  }

  void emitError(HardwareFailure failure) {
    _controller.add(left(failure));
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  late _FakeProximityService service;
  late ProximityBloc bloc;

  setUp(() {
    service = _FakeProximityService();
    bloc = ProximityBloc(service: service);
  });

  tearDown(() async {
    await bloc.close();
    await service.dispose();
  });

  testWidgets('muestra estado Cerca / Lejos y error con reintento', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.standard,
        home: BlocProvider<ProximityBloc>.value(
          value: bloc..add(const SensorStarted()),
          child: const ProximityView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(ProximityStrings.title), findsOneWidget);

    service.emitNear(true);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.text(ProximityStrings.near), findsOneWidget);

    service.emitNear(false);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.text(ProximityStrings.far), findsOneWidget);

    service.emitError(const UnsupportedFailure('No disponible'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.text('No disponible'), findsOneWidget);
  });
}
