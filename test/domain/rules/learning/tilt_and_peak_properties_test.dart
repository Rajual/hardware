import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/rules/learning/learning_constants.dart';
import 'package:hardware/domain/rules/learning/peak_rules.dart';
import 'package:hardware/domain/rules/learning/tilt_rules.dart';

final _cfg = ExploreConfig(numRuns: 100);
final _epoch = DateTime.utc(2024);

// Componentes en m/s² con resolución de 0.01, entre -30 y 30.
double _comp(int v) => (v - 3000) / 100;

/// Muestra del acelerómetro con retardo previo, codificada en un entero:
/// tipo 0 = plano, 1 = inclinada ~37°, 2 = aleatoria.
({AccelObservation obs, int deltaMs}) _decodeSample(int v) {
  final kind = v % 3;
  final rest = v ~/ 3;
  final deltaMs = rest % 701;
  final p = rest ~/ 701;
  final a = p % 61;
  final b = (p ~/ 61) % 61;
  final c = (p ~/ 3721) % 61;
  final obs = switch (kind) {
    0 => AccelObservation(
      (a - 30) / 40,
      (b - 30) / 40,
      (c % 2 == 0 ? 1 : -1) * (9.3 + c / 100),
    ),
    1 => AccelObservation(6 + a / 100, (b - 30) / 100, 8 + c / 100),
    _ => AccelObservation((a - 30) / 2, (b - 30) / 2, (c - 30) / 2),
  };
  return (obs: obs, deltaMs: deltaMs);
}

List<({AccelObservation obs, DateTime at})> _decodeSamples(List<int> raw) {
  var micros = 0;
  return [
    for (final v in raw)
      () {
        final s = _decodeSample(v);
        micros += s.deltaMs * 1000;
        return (obs: s.obs, at: _epoch.add(Duration(microseconds: micros)));
      }(),
  ];
}

/// Referencia: ¿existe un tramo continuo ≥ [holdSeconds] donde se cumple
/// [cond]? Las marcas son no decrecientes.
bool _referenceHold(
  List<({AccelObservation obs, DateTime at})> samples,
  bool Function(AccelObservation) cond,
  double holdSeconds,
) {
  DateTime? start;
  for (final s in samples) {
    if (!cond(s.obs)) {
      start = null;
      continue;
    }
    start ??= s.at;
    if (s.at.difference(start).inMicroseconds / 1e6 >= holdSeconds) {
      return true;
    }
  }
  return false;
}

bool _runDetector(
  StepDetector<AccelObservation> detector,
  List<({AccelObservation obs, DateTime at})> samples,
) {
  var d = detector;
  for (final s in samples) {
    final r = d.advance(s.obs, s.at);
    if (r.done) return true;
    d = r.next;
  }
  return false;
}

/// Magnitud (señal = magnitud − g) y marca a partir de un entero.
({AccelObservation obs, int deltaMs}) _decodePeak(int v, double maxSignal) {
  final levels = (maxSignal + 5) * 100 + 1;
  final signal = (v % levels.round()) / 100 - 5;
  final deltaMs = (v ~/ levels.round()) % 700;
  return (
    obs: AccelObservation(0, 0, kStandardGravity + signal),
    deltaMs: deltaMs,
  );
}

List<({AccelObservation obs, DateTime at})> _decodePeaks(
  List<int> raw,
  double maxSignal,
) {
  var micros = 0;
  return [
    for (final v in raw)
      () {
        final s = _decodePeak(v, maxSignal);
        micros += s.deltaMs * 1000;
        return (obs: s.obs, at: _epoch.add(Duration(microseconds: micros)));
      }(),
  ];
}

/// Referencia simple: cruces ascendentes del umbral con intervalo mínimo.
List<DateTime> _referenceEvents(
  List<({AccelObservation obs, DateTime at})> samples,
  double threshold,
  int minIntervalMs,
) {
  final events = <DateTime>[];
  var wasAbove = false;
  for (final s in samples) {
    final above = s.obs.magnitude - kStandardGravity > threshold;
    if (above && !wasAbove) {
      if (events.isEmpty ||
          s.at.difference(events.last).inMilliseconds >= minIntervalMs) {
        events.add(s.at);
      }
    }
    wasAbove = above;
  }
  return events;
}

void main() {
  // Feature: interactive-hardware-demos, Property 6: Ángulo de inclinación acotado e invariante
  // Validates: Requirements 2.3, 2.4
  Glados3(
    any.intInRange(0, 6001),
    any.intInRange(0, 6001),
    any.intInRange(0, 6001),
    _cfg,
  ).test('Property 6: ángulo de inclinación acotado e invariante', (
    xi,
    yi,
    zi,
  ) {
    final x = _comp(xi);
    final y = _comp(yi);
    final z = _comp(zi);
    final mag = math.sqrt(x * x + y * y + z * z);
    final angle = tiltAngleDegrees(x, y, z);

    if (mag >= kMinReliableMagnitude) {
      ft.expect(AccelObservation(x, y, z).isReliable, isTrue);
      ft.expect(angle >= 0 && angle <= 90, isTrue);
      // Invariante ante factores positivos ≥ 1 (mantienen la fiabilidad).
      for (final k in [1.5, 3.0, 17.0]) {
        ft.expect(tiltAngleDegrees(x * k, y * k, z * k), closeTo(angle, 1e-6));
      }
      // Invariante ante el signo de z.
      ft.expect(tiltAngleDegrees(x, y, -z), closeTo(angle, 1e-9));
    } else {
      ft.expect(angle, 0);
      ft.expect(AccelObservation(x, y, z).isReliable, isFalse);
    }
  });

  // Feature: interactive-hardware-demos, Property 6: Ángulo de inclinación acotado e invariante
  // Validates: Requirements 2.4
  Glados3(
    any.intInRange(-28, 29),
    any.intInRange(-28, 29),
    any.intInRange(-28, 29),
    _cfg,
  ).test('Property 6: magnitud menor a 0.5 devuelve 0° y no es fiable', (
    xi,
    yi,
    zi,
  ) {
    final x = xi / 100;
    final y = yi / 100;
    final z = zi / 100;
    ft.expect(tiltAngleDegrees(x, y, z), 0);
    ft.expect(AccelObservation(x, y, z).isReliable, isFalse);
  });

  // Feature: interactive-hardware-demos, Property 7: Detectores plano e inclinación con retención
  // Validates: Requirements 2.1, 2.2
  Glados(
    any.listWithLengthInRange(0, 40, any.intInRange(0, 3 * 701 * 61 * 61 * 61)),
    _cfg,
  ).test('Property 7: detectores plano e inclinación con retención', (raw) {
    final samples = _decodeSamples(raw);

    final flatExpected = _referenceHold(
      samples,
      (o) =>
          o.z.abs() >= kFlatMinZ &&
          o.x.abs() <= kFlatMaxXY &&
          o.y.abs() <= kFlatMaxXY,
      kFlatHoldSeconds,
    );
    ft.expect(_runDetector(const FlatDetector(), samples), flatExpected);

    final tiltExpected = _referenceHold(samples, (o) {
      if (o.magnitude < kMinReliableMagnitude) return false;
      final deg =
          math.atan2(math.sqrt(o.x * o.x + o.y * o.y), o.z.abs()) *
          180 /
          math.pi;
      return deg >= kTiltMinDegrees;
    }, kTiltHoldSeconds);
    ft.expect(_runDetector(const TiltDetector(), samples), tiltExpected);
  });

  // Feature: interactive-hardware-demos, Property 8: Contador de picos coherente con un modelo de referencia
  // Validates: Requirements 2.5, 19.1
  Glados(
    any.listWithLengthInRange(0, 80, any.intInRange(0, 1 << 22)),
    _cfg,
  ).test('Property 8: contador de pasos coherente con la referencia', (raw) {
    final samples = _decodePeaks(raw, 15);
    final expected = _referenceEvents(
      samples,
      kStepPeakThreshold,
      kStepMinIntervalMs,
    );
    var c = const PeakCounter.steps();
    for (final s in samples) {
      c = c.advance(s.obs, s.at).next as PeakCounter;
    }
    ft.expect(c.count, expected.length);
    ft.expect(c.events, expected);
    for (var i = 1; i < c.events.length; i++) {
      ft.expect(
        c.events[i].difference(c.events[i - 1]).inMilliseconds >=
            kStepMinIntervalMs,
        isTrue,
      );
    }
  });

  // Feature: interactive-hardware-demos, Property 8: Contador de picos coherente con un modelo de referencia
  // Validates: Requirements 2.5
  Glados(
    any.listWithLengthInRange(0, 80, any.intInRange(0, 1 << 22)),
    _cfg,
  ).test('Property 8: sacudida si y solo si 3 eventos en 1.5 s', (raw) {
    final samples = _decodePeaks(raw, 30);
    final events = _referenceEvents(samples, kShakeThreshold, 0);
    final windowUs = (kShakeWindowSeconds * 1e6).round();
    var expected = false;
    for (var i = 0; i + kShakeCount - 1 < events.length; i++) {
      if (events[i + kShakeCount - 1].difference(events[i]).inMicroseconds <=
          windowUs) {
        expected = true;
        break;
      }
    }
    ft.expect(_runDetector(const PeakCounter.shake(), samples), expected);
  });
}
