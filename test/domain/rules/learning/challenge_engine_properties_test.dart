import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/rules/learning/challenge_engine.dart';

import '../../../support/generators/learning_generators.dart';

final _cfg = ExploreConfig(numRuns: 100);

ChallengeProgress _apply(
  ChallengeEngine<double> engine,
  ChallengeProgress p,
  EngineEvent e,
) => switch (e.kind) {
  EventKind.observe => engine.advance(p, e.value, e.at),
  EventKind.skip => engine.skip(p),
  EventKind.retry => engine.retryStep(p),
};

ChallengeProgress _run(
  ChallengeEngine<double> engine,
  Iterable<EngineEvent> events,
) {
  var p = engine.start();
  for (final e in events) {
    p = _apply(engine, p, e);
  }
  return p;
}

void main() {
  // Feature: interactive-hardware-demos, Property 1: Invariante de estados del motor de retos
  // Validates: Requirements 1.2, 1.3, 1.4, 1.7
  Glados2(any.syntheticChallenge, any.engineEvents, _cfg).test(
    'Property 1: invariante de estados del motor de retos',
    (challenge, events) {
      final engine = challenge.buildEngine();
      var p = engine.start();
      final n = challenge.specs.length;

      void check() {
        ft.expect(p.steps.length, n);
        // Como máximo un paso activo (en curso o agotado esperando acción).
        final active = p.steps
            .where(
              (s) => s == StepStatus.inProgress || s == StepStatus.timedOut,
            )
            .length;
        ft.expect(active <= 1, isTrue);
        final inProgress = p.steps
            .where((s) => s == StepStatus.inProgress)
            .length;
        ft.expect(inProgress <= 1, isTrue);

        if (p.currentIndex >= 0) {
          for (var i = 0; i < p.currentIndex; i++) {
            ft.expect(
              p.steps[i] == StepStatus.completed ||
                  p.steps[i] == StepStatus.skipped,
              isTrue,
            );
          }
          for (var i = p.currentIndex + 1; i < n; i++) {
            ft.expect(p.steps[i], StepStatus.pending);
          }
        } else {
          // Sin paso en curso: todos terminales.
          for (final s in p.steps) {
            ft.expect(
              s == StepStatus.completed || s == StepStatus.skipped,
              isTrue,
            );
          }
        }

        // Completado solo si nada queda activo/pendiente y hubo al menos un
        // paso realmente completado (los omitidos no cuentan).
        final noOpen = p.steps.every(
          (s) => s == StepStatus.completed || s == StepStatus.skipped,
        );
        final anyCompleted = p.steps.any((s) => s == StepStatus.completed);
        ft.expect(p.isCompleted, noOpen && anyCompleted);
      }

      check();
      for (final e in events) {
        p = _apply(engine, p, e);
        check();
      }
    },
  );

  // Feature: interactive-hardware-demos, Property 2: Progreso acotado
  // Validates: Requirements 1.5
  Glados2(any.syntheticChallenge, any.engineEvents, _cfg).test(
    'Property 2: el progreso del paso en curso está en [0, 1]',
    (challenge, events) {
      final engine = challenge.buildEngine();
      var p = engine.start();
      for (final e in events) {
        p = _apply(engine, p, e);
        ft.expect(p.currentProgress >= 0.0 && p.currentProgress <= 1.0, isTrue);
      }
    },
  );

  // Feature: interactive-hardware-demos, Property 3: Agotamiento por tiempo
  // Validates: Requirements 1.6, 14.3
  Glados2(any.intInRange(1, 6), any.timestampDeltas, _cfg).test(
    'Property 3: agota el paso solo cuando el tiempo descontado supera T',
    (timeoutSeconds, deltas) {
      // Detector que nunca se cumple (umbral inalcanzable).
      final engine = ChallengeEngine<double>([
        StepSpec<double>(
          id: StepKey.accelFlat,
          timeoutSeconds: timeoutSeconds,
          detector: const SyntheticDetector(threshold: 1e9),
        ),
      ]);
      final times = decodeTimestamps(deltas);
      var p = engine.start();

      // Modelo de referencia.
      DateTime? startedAt;
      DateTime? last;
      var paused = Duration.zero;
      var modelTimedOut = false;

      for (final at in times) {
        p = engine.advance(p, 0.0, at);
        if (modelTimedOut) {
          // Tras agotarse, el motor espera acción del usuario.
          ft.expect(p.steps.single, StepStatus.timedOut);
          continue;
        }
        if (startedAt == null) {
          startedAt = at;
        } else {
          final gap = at.difference(last!);
          if (gap > kChallengePauseGap) paused += gap;
        }
        last = at;
        final elapsed = at.difference(startedAt) - paused;
        modelTimedOut = elapsed > Duration(seconds: timeoutSeconds);
        ft.expect(
          p.steps.single,
          modelTimedOut ? StepStatus.timedOut : StepStatus.inProgress,
        );
      }
    },
  );

  // Feature: interactive-hardware-demos, Property 4: Determinismo y reinicio
  // Validates: Requirements 1.8, 1.9, 1.10
  Glados2(any.syntheticChallenge, any.engineEvents, _cfg).test(
    'Property 4: determinismo y reinicio',
    (challenge, events) {
      final first = _run(challenge.buildEngine(), events);
      final second = _run(challenge.buildEngine(), events);
      ft.expect(second, first);

      // Reiniciar el mismo motor desde un estado alcanzado devuelve el
      // estado inicial y repetir la secuencia reproduce el resultado.
      final engine = challenge.buildEngine();
      final initial = engine.start();
      final reached = _run(engine, events);
      ft.expect(reached, first);
      ft.expect(engine.reset(), initial);
      var p = engine.reset();
      for (final e in events) {
        p = _apply(engine, p, e);
      }
      ft.expect(p, first);
    },
  );

  // Feature: interactive-hardware-demos, Property 5: Observaciones no finitas se ignoran
  // Validates: Requirements 1.11
  Glados3(any.syntheticChallenge, any.engineEvents, any.noiseCodes, _cfg).test(
    'Property 5: observaciones no finitas no cambian el estado final',
    (challenge, events, noise) {
      final clean = _run(challenge.buildEngine(), events);

      final engine = challenge.buildEngine();
      var p = engine.start();
      for (var i = 0; i < events.length; i++) {
        if (noise.isNotEmpty) {
          final code = noise[i % noise.length];
          if (code != 0) {
            p = engine.advance(p, nonFiniteValue(code), events[i].at);
          }
        }
        p = _apply(engine, p, events[i]);
      }
      ft.expect(p, clean);
    },
  );
}
