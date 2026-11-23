import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/ui_rate_limiter.dart';
import 'package:hardware/features/proximity/domain/proximity_service.dart';
import 'package:hardware/features/proximity/presentation/bloc/proximity_bloc.dart';
import 'package:hardware/features/proximity/presentation/view/proximity_view.dart';

class _FakeProximityService implements ProximityService {
  final StreamController<Result<ProximitySample>> controller =
      StreamController<Result<ProximitySample>>.broadcast();

  void emitSample(ProximitySample sample) => controller.add(right(sample));

  @override
  Stream<Result<bool>> watch() =>
      controller.stream.map((r) => r.map((s) => s.near));

  @override
  Stream<Result<ProximitySample>> watchDetailed() => controller.stream;

  Future<void> dispose() => controller.close();
}

void main() {
  testWidgets(
    'actualiza radar, telemetría, contador y completa las 3 misiones del reto',
    (tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      var fakeNow = DateTime(2026, 11, 23, 10, 30);
      final service = _FakeProximityService();
      final bloc = ProximityBloc(
        service: service,
        limiter: UiRateLimiter(maxPerSecond: 1000),
        clock: () => fakeNow,
      )..add(const SensorStarted());
      addTearDown(() async {
        await bloc.close();
        await service.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.standard,
          home: BlocProvider<ProximityBloc>.value(
            value: bloc,
            child: ProximityView(clock: () => fakeNow),
          ),
        ),
      );
      await tester.pump();

      // 1. Estado inicial: Lejos (5.0 cm) en un sensor virtual ProToS
      service.emitSample(
        const ProximitySample(
          near: false,
          rawNear: false,
          opticalNear: false,
          distanceCm: 5.0,
          maxRangeCm: 5.0,
          proximityFraction: 0.0,
          lux: 200,
          baselineLux: 200,
          occlusionFraction: 0.0,
          tiltDegrees: 10,
          isVirtual: true,
          sensorName: 'Ear Hover Proximity Sensor (ProToS)',
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Lejos'), findsOneWidget);
      expect(find.text('~5.0 cm'), findsOneWidget);
      expect(find.text('0 / 3'), findsOneWidget);

      // 2. Misión 1 + Misión 3: Pulso rápido con inclinación >= 45° (Gesto ProToS)
      fakeNow = fakeNow.add(const Duration(milliseconds: 200));
      service.emitSample(
        const ProximitySample(
          near: true,
          rawNear: false,
          opticalNear: true,
          distanceCm: 0.5,
          maxRangeCm: 5.0,
          proximityFraction: 0.9,
          lux: 20,
          baselineLux: 200,
          occlusionFraction: 0.9,
          tiltDegrees: 62,
          isVirtual: true,
          sensorName: 'Ear Hover Proximity Sensor (ProToS)',
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.text('Cerca'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('proximity_detection_count')))
            .data,
        '1',
      );
      // Misión 3 completada (inclinación 62° >= 45° + Cerca)
      expect(find.text('1 / 3'), findsOneWidget);

      // Retirar la mano tras 600 ms (< 1.5 s) -> completa Misión 1 (Pulso rápido)
      fakeNow = fakeNow.add(const Duration(milliseconds: 600));
      service.emitSample(
        const ProximitySample(
          near: false,
          distanceCm: 5.0,
          maxRangeCm: 5.0,
          proximityFraction: 0.0,
          lux: 200,
          baselineLux: 200,
          occlusionFraction: 0.0,
          tiltDegrees: 15,
          isVirtual: true,
          sensorName: 'Ear Hover Proximity Sensor (ProToS)',
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('2 / 3'), findsOneWidget);

      // 3. Misión 2: Cobertura sostenida durante >= 2.0 segundos
      fakeNow = fakeNow.add(const Duration(milliseconds: 300));
      service.emitSample(
        const ProximitySample(
          near: true,
          opticalNear: true,
          distanceCm: 0.2,
          maxRangeCm: 5.0,
          proximityFraction: 0.95,
          lux: 10,
          baselineLux: 200,
          occlusionFraction: 0.95,
          tiltDegrees: 20,
          isVirtual: true,
        ),
      );
      await tester.pump();
      await tester.pump();

      fakeNow = fakeNow.add(const Duration(milliseconds: 2100));
      await tester.pump(const Duration(milliseconds: 2100));

      expect(find.text('3 / 3'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('proximity_detection_count')))
            .data,
        '2',
      );

      // Al retirar la mano se detiene el cronómetro periódico de cobertura.
      fakeNow = fakeNow.add(const Duration(milliseconds: 200));
      service.emitSample(
        const ProximitySample(
          near: false,
          distanceCm: 5.0,
          maxRangeCm: 5.0,
        ),
      );
      await tester.pump();
      await tester.pump();
    },
  );
}
