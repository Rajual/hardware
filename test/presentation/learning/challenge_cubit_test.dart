import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/rules/learning/challenge_engine.dart';
import 'package:hardware/presentation/learning/bloc/challenge_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/generators/learning_generators.dart';

class _MockEngine extends Mock implements ChallengeEngine<double> {}

/// Motor real de dos pasos: el primero se cumple con valores >= 10, el
/// segundo con valores >= 1. Los tiempos máximos son parámetros.
ChallengeEngine<double> _engine({int first = 5, int second = 5}) =>
    ChallengeEngine<double>([
      StepSpec<double>(
        id: StepKey.accelFlat,
        timeoutSeconds: first,
        detector: const SyntheticDetector(threshold: 10),
      ),
      StepSpec<double>(
        id: StepKey.accelTilt,
        timeoutSeconds: second,
        detector: const SyntheticDetector(threshold: 1),
      ),
    ]);

DateTime _at(int ms) => kGeneratedEpoch.add(Duration(milliseconds: ms));

void main() {
  group('ChallengeCubit con motor simulado', () {
    late _MockEngine engine;
    const initial = ChallengeProgress(
      steps: [StepStatus.inProgress],
      currentIndex: 0,
    );
    const other = ChallengeProgress(steps: [StepStatus.skipped]);

    setUp(() {
      engine = _MockEngine();
      when(() => engine.start()).thenReturn(initial);
    });

    test('el estado inicial es el de engine.start()', () {
      final cubit = ChallengeCubit<double>(engine);
      expect(cubit.state, initial);
      verify(() => engine.start()).called(1);
      cubit.close();
    });

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'observe delega en engine.advance con la marca de la muestra',
      build: () {
        when(() => engine.advance(initial, 3, _at(10))).thenReturn(other);
        return ChallengeCubit<double>(engine);
      },
      act: (c) => c.observe(3, _at(10)),
      expect: () => [other],
      verify: (_) =>
          verify(() => engine.advance(initial, 3, _at(10))).called(1),
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'skip delega en engine.skip',
      build: () {
        when(() => engine.skip(initial)).thenReturn(other);
        return ChallengeCubit<double>(engine);
      },
      act: (c) => c.skip(),
      expect: () => [other],
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'retryStep delega en engine.retryStep',
      build: () {
        when(() => engine.retryStep(initial)).thenReturn(other);
        return ChallengeCubit<double>(engine);
      },
      act: (c) => c.retryStep(),
      expect: () => [other],
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'reset delega en engine.reset',
      build: () {
        when(() => engine.reset()).thenReturn(other);
        return ChallengeCubit<double>(engine);
      },
      act: (c) => c.reset(),
      expect: () => [other],
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'no emite si el motor devuelve el mismo estado',
      build: () {
        when(() => engine.advance(initial, 0, _at(0))).thenReturn(initial);
        return ChallengeCubit<double>(engine);
      },
      seed: () => initial,
      act: (c) => c.observe(0, _at(0)),
      expect: () => <ChallengeProgress>[],
    );
  });

  group('ChallengeCubit con motor real', () {
    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'inicio: primer paso en curso y el resto pendiente',
      build: () => ChallengeCubit<double>(_engine()),
      verify: (c) {
        expect(c.state.steps, [StepStatus.inProgress, StepStatus.pending]);
        expect(c.state.currentIndex, 0);
        expect(c.state.currentProgress, 0);
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'avance: progreso parcial y luego paso completado',
      build: () => ChallengeCubit<double>(_engine()),
      act: (c) {
        c.observe(2, _at(0));
        c.observe(10, _at(100));
      },
      verify: (c) {
        expect(c.state.steps, [StepStatus.completed, StepStatus.inProgress]);
        expect(c.state.currentIndex, 1);
      },
      expect: () => [
        isA<ChallengeProgress>().having(
          (s) => s.currentProgress,
          'progress',
          closeTo(0.2, 1e-9),
        ),
        isA<ChallengeProgress>().having((s) => s.currentIndex, 'index', 1),
      ],
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'completar todos los pasos deja el reto completado',
      build: () => ChallengeCubit<double>(_engine()),
      act: (c) {
        c.observe(10, _at(0));
        c.observe(5, _at(100));
      },
      verify: (c) {
        expect(c.state.isCompleted, isTrue);
        expect(c.state.currentIndex, -1);
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'observaciones no finitas se ignoran sin emitir',
      build: () => ChallengeCubit<double>(_engine()),
      seed: () => const ChallengeProgress(
        steps: [StepStatus.inProgress, StepStatus.pending],
        currentIndex: 0,
      ),
      act: (c) {
        c.observe(double.nan, _at(0));
        c.observe(double.infinity, _at(10));
      },
      expect: () => <ChallengeProgress>[],
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'omitir: el paso queda omitido y avanza al siguiente',
      build: () => ChallengeCubit<double>(_engine()),
      act: (c) => c.skip(),
      verify: (c) {
        expect(c.state.steps, [StepStatus.skipped, StepStatus.inProgress]);
        expect(c.state.currentIndex, 1);
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'omitir todos los pasos no cuenta como reto completado',
      build: () => ChallengeCubit<double>(_engine()),
      act: (c) {
        c.skip();
        c.skip();
      },
      verify: (c) {
        expect(c.state.steps, [StepStatus.skipped, StepStatus.skipped]);
        expect(c.state.isCompleted, isFalse);
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'reintentar: un paso agotado vuelve a estar en curso',
      build: () => ChallengeCubit<double>(_engine(first: 1)),
      act: (c) {
        c.observe(0, _at(0));
        c.observe(0, _at(1500)); // 1.5 s > 1 s, sin pausa (hueco < 2 s)
        c.retryStep();
      },
      verify: (c) {
        expect(c.state.steps.first, StepStatus.inProgress);
        expect(c.state.currentProgress, 0);
        expect(c.state.currentStartedAt, isNull);
        expect(c.state.pausedTotal, Duration.zero);
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'un paso agotado queda en timedOut antes de reintentar',
      build: () => ChallengeCubit<double>(_engine(first: 1)),
      act: (c) {
        c.observe(0, _at(0));
        c.observe(0, _at(1500));
      },
      verify: (c) => expect(c.state.steps.first, StepStatus.timedOut),
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'reintentar sin paso agotado no emite',
      build: () => ChallengeCubit<double>(_engine()),
      seed: () => const ChallengeProgress(
        steps: [StepStatus.inProgress, StepStatus.pending],
        currentIndex: 0,
      ),
      act: (c) => c.retryStep(),
      expect: () => <ChallengeProgress>[],
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'reiniciar: vuelve al estado inicial tras avanzar',
      build: () => ChallengeCubit<double>(_engine()),
      act: (c) {
        c.observe(10, _at(0));
        c.reset();
      },
      verify: (c) {
        expect(c.state.steps, [StepStatus.inProgress, StepStatus.pending]);
        expect(c.state.currentIndex, 0);
        expect(c.state.lastObservationAt, isNull);
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'hueco por pausa (> 2 s) se descuenta y no agota el paso',
      build: () => ChallengeCubit<double>(_engine(first: 3)),
      act: (c) {
        c.observe(0, _at(0));
        c.observe(0, _at(4000)); // hueco de 4 s > 3 s de límite
      },
      verify: (c) {
        expect(c.state.steps.first, StepStatus.inProgress);
        expect(c.state.pausedTotal, const Duration(seconds: 4));
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'hueco de exactamente 2 s no es pausa y sí consume tiempo',
      build: () => ChallengeCubit<double>(_engine(first: 1)),
      act: (c) {
        c.observe(0, _at(0));
        c.observe(0, _at(2000));
      },
      verify: (c) {
        expect(c.state.pausedTotal, Duration.zero);
        expect(c.state.steps.first, StepStatus.timedOut);
      },
    );

    blocTest<ChallengeCubit<double>, ChallengeProgress>(
      'marcas anteriores a la última se ignoran',
      build: () => ChallengeCubit<double>(_engine()),
      act: (c) {
        c.observe(2, _at(500));
        c.observe(10, _at(100));
      },
      verify: (c) {
        expect(c.state.steps.first, StepStatus.inProgress);
        expect(c.state.lastObservationAt, _at(500));
      },
    );
  });
}
