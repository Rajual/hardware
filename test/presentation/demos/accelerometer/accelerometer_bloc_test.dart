import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/features/accelerometer/domain/accel_sample.dart';
import 'package:hardware/features/accelerometer/domain/accelerometer_service.dart';
import 'package:hardware/features/accelerometer/presentation/bloc/accelerometer_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockAccelerometerService extends Mock implements AccelerometerService {}

/// Pruebas de `AccelerometerBloc` (Requisitos 4.1-4.9, 16.1).
void main() {
  late _MockAccelerometerService service;
  late StreamController<Result<AccelSample>> controller;

  final sample = AccelSample(x: 1, y: 2, z: 3, at: DateTime.utc(2024));
  const settle = Duration(milliseconds: 20);

  setUpAll(() => registerFallbackValue(SamplingRate.normal));

  setUp(() {
    service = _MockAccelerometerService();
    // Broadcast: admite resuscripciones y `close()` sin oyentes.
    controller = StreamController<Result<AccelSample>>.broadcast();
    when(() => service.watch(any())).thenAnswer((_) => controller.stream);
  });

  tearDown(() async {
    if (!controller.isClosed) await controller.close();
  });

  AccelerometerBloc build() => AccelerometerBloc(service: service);

  group('AccelerometerBloc', () {
    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelStarted suscribe con la frecuencia por defecto de 200 ms (4.1)',
      build: build,
      act: (bloc) => bloc.add(const AccelStarted()),
      expect: () => [
        const AccelerometerState(
          rate: SamplingRate.normal,
          subscriptionActive: true,
        ),
      ],
      verify: (_) {
        expect(SamplingRate.normal.milliseconds, 200);
        verify(() => service.watch(SamplingRate.normal)).called(1);
      },
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelRateChanged resuscribe con la nueva frecuencia (4.5)',
      build: build,
      act: (bloc) {
        bloc
          ..add(const AccelStarted())
          ..add(const AccelRateChanged(SamplingRate.game));
      },
      wait: settle,
      expect: () => [
        const AccelerometerState(subscriptionActive: true),
        const AccelerometerState(
          rate: SamplingRate.game,
          subscriptionActive: true,
        ),
      ],
      verify: (_) {
        verify(() => service.watch(SamplingRate.normal)).called(1);
        verify(() => service.watch(SamplingRate.game)).called(1);
      },
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelSampleReceived publica la última muestra (4.2, 4.3)',
      build: build,
      act: (bloc) async {
        bloc.add(const AccelStarted());
        await Future<void>.delayed(settle);
        controller.add(Right(sample));
      },
      wait: settle,
      expect: () => [
        const AccelerometerState(subscriptionActive: true),
        AccelerometerState(subscriptionActive: true, lastSample: sample),
      ],
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelErrorReceived (fallo tipado) detiene la suscripción y conserva '
      'la última muestra (4.7)',
      build: build,
      act: (bloc) async {
        bloc.add(const AccelStarted());
        await Future<void>.delayed(settle);
        controller.add(Right(sample));
        await Future<void>.delayed(settle);
        controller.add(const Left(PermissionFailure('denegado')));
      },
      wait: settle,
      expect: () => [
        const AccelerometerState(subscriptionActive: true),
        AccelerometerState(subscriptionActive: true, lastSample: sample),
        AccelerometerState(
          lastSample: sample,
          error: const PermissionFailure('denegado'),
        ),
      ],
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelErrorReceived directo emite el error tipado (4.7)',
      build: build,
      act: (bloc) => bloc.add(const AccelErrorReceived(IoFailure('fallo'))),
      expect: () => [const AccelerometerState(error: IoFailure('fallo'))],
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelRetryRequested vuelve a suscribir tras un error (4.8)',
      build: build,
      seed: () => const AccelerometerState(error: IoFailure('fallo')),
      act: (bloc) => bloc.add(const AccelRetryRequested()),
      expect: () => [
        const AccelerometerState(
          subscriptionActive: true,
          error: IoFailure('fallo'),
        ),
      ],
      verify: (_) => verify(() => service.watch(SamplingRate.normal)).called(1),
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelRetryRequested sin sensor vuelve a suscribirse al mismo '
      'servicio real (4.9); nunca cambia a una implementación simulada',
      build: build,
      seed: () => const AccelerometerState(error: UnsupportedFailure('sin')),
      act: (bloc) => bloc.add(const AccelRetryRequested()),
      expect: () => [
        const AccelerometerState(
          subscriptionActive: true,
          error: UnsupportedFailure('sin'),
        ),
      ],
      verify: (_) => verify(() => service.watch(SamplingRate.normal)).called(1),
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelPaused cancela la suscripción (13.5)',
      build: build,
      act: (bloc) async {
        bloc.add(const AccelStarted());
        await Future<void>.delayed(settle);
        bloc.add(const AccelPaused());
      },
      wait: settle,
      expect: () => [
        const AccelerometerState(subscriptionActive: true),
        const AccelerometerState(),
      ],
      verify: (_) => expect(controller.hasListener, isFalse),
    );

    blocTest<AccelerometerBloc, AccelerometerState>(
      'AccelResumed reactiva la suscripción previa (13.6)',
      build: build,
      act: (bloc) async {
        bloc.add(const AccelStarted());
        await Future<void>.delayed(settle);
        bloc.add(const AccelPaused());
        await Future<void>.delayed(settle);
        bloc.add(const AccelResumed());
      },
      wait: settle,
      expect: () => [
        const AccelerometerState(subscriptionActive: true),
        const AccelerometerState(),
        const AccelerometerState(subscriptionActive: true),
      ],
      verify: (_) => verify(() => service.watch(SamplingRate.normal)).called(2),
    );
  });
}
