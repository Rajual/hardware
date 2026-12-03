import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/light_sensor/domain/light_sensor_service.dart';
import 'package:hardware/features/light_sensor/presentation/bloc/light_bloc.dart';
import 'package:hardware/features/light_sensor/presentation/view/light_view.dart';

class _FakeLightService implements LightSensorService {
  final _controller = StreamController<Result<double>>.broadcast();
  int subscriptions = 0;

  @override
  Stream<Result<double>> watch() {
    subscriptions++;
    return _controller.stream;
  }

  void emitLux(double lux) => _controller.add(right(lux));
  void emitError(HardwareFailure f) => _controller.add(left(f));
  Future<void> dispose() => _controller.close();
}

void main() {
  late _FakeLightService service;
  late LightBloc bloc;

  setUp(() {
    service = _FakeLightService();
    bloc = LightBloc(service: service);
  });

  tearDown(() async {
    await bloc.close();
    await service.dispose();
  });

  testWidgets('muestra lux, categoría y banner de fallo con reintento', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.standard,
        home: BlocProvider<LightBloc>.value(
          value: bloc..add(const SensorStarted()),
          child: const LightView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    service.emitLux(300);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.text('300 lx'), findsOneWidget);
    expect(find.text('Interior'), findsOneWidget);

    service.emitError(const UnsupportedFailure('Sensor ausente'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    expect(find.text('Sensor ausente'), findsOneWidget);

    final prevSubs = service.subscriptions;
    await tester.tap(find.text('Reintentar'));
    await tester.pump();
    expect(service.subscriptions, prevSubs + 1);
  });
}
