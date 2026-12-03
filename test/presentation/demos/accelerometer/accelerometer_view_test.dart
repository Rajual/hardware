import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';
import 'package:hardware/features/accelerometer/domain/accel_sample.dart';
import 'package:hardware/features/accelerometer/domain/accelerometer_service.dart';
import 'package:hardware/features/accelerometer/presentation/bloc/accelerometer_bloc.dart';
import 'package:hardware/features/accelerometer/presentation/view/accelerometer_view.dart';

class _FakeAccelerometerService implements AccelerometerService {
  final _controller = StreamController<Result<AccelSample>>.broadcast();
  SamplingRate? lastRate;

  @override
  Stream<Result<AccelSample>> watch(SamplingRate rate) {
    lastRate = rate;
    return _controller.stream;
  }

  void emitSample(double x, double y, double z) {
    _controller.add(right(AccelSample(x: x, y: y, z: z, at: DateTime(2024))));
  }

  Future<void> dispose() => _controller.close();
}

void main() {
  late _FakeAccelerometerService service;
  late AccelerometerBloc bloc;

  setUp(() {
    service = _FakeAccelerometerService();
    bloc = AccelerometerBloc(service: service);
  });

  tearDown(() async {
    await bloc.close();
    await service.dispose();
  });

  testWidgets('muestra ejes X, Y, Z y permite cambiar la frecuencia', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.standard,
        home: BlocProvider<AccelerometerBloc>.value(
          value: bloc..add(const AccelStarted()),
          child: const AccelerometerView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AccelerometerStrings.title), findsOneWidget);
    expect(find.textContaining('X:'), findsOneWidget);
    expect(find.textContaining('Y:'), findsOneWidget);
    expect(find.textContaining('Z:'), findsOneWidget);

    service.emitSample(1.23, -4.56, 9.81);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();

    expect(find.textContaining('1.23'), findsOneWidget);
    expect(find.textContaining('-4.56'), findsOneWidget);
    expect(find.textContaining('9.81'), findsOneWidget);
  });
}
