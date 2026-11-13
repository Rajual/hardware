import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/pointer_state.dart';
import 'package:hardware/domain/rules/pointer_rules.dart';

final _cfg = ExploreConfig(numRuns: 100);

/// Decodifica un entero en un evento: `v % 4` es el tipo y `v ~/ 4` elige un
/// gesto (0..4) o ninguno (5).
PointerInput _decode(int v) {
  final kind = PointerEventKind.values[v % 4];
  final g = v ~/ 4;
  final gesture = g < GestureKind.values.length ? GestureKind.values[g] : null;
  return PointerInput(kind, gesture: gesture);
}

void main() {
  // Feature: native-hardware-showcase-app, Property 15: El contador de punteros nunca es negativo
  // Validates: Requirements 7.9, 7.10
  Glados(any.list(any.intInRange(0, 24)), _cfg).test(
    'Property 15: active >= 0, 0 tras retirar todos y se conserva el último gesto',
    (codes) {
      final events = codes.map(_decode).toList();
      var state = const PointerState();
      GestureKind? expectedGesture;

      for (final e in events) {
        state = reducePointers(state, e);
        if (e.gesture != null) expectedGesture = e.gesture;
        ft.expect(state.active, greaterThanOrEqualTo(0));
      }
      ft.expect(state.lastGesture, expectedGesture);

      // Retirar todos los punteros: el contador llega a 0 y el gesto se conserva.
      for (var i = 0; i < events.length; i++) {
        state = reducePointers(state, const PointerInput.up());
        ft.expect(state.active, greaterThanOrEqualTo(0));
      }
      ft.expect(state.active, 0);
      ft.expect(state.lastGesture, expectedGesture);
    },
  );

  // Feature: native-hardware-showcase-app, Property 16: Tasa de refresco a partir de duraciones de fotograma
  // Validates: Requirements 7.11
  Glados2(any.intInRange(1, 1000), any.intInRange(1, 30), _cfg).test(
    'Property 16: refreshRateHz = 1000/d para duración constante d ms',
    (dMs, count) {
      final durations = List.filled(count, Duration(milliseconds: dMs));
      final hz = refreshRateHz(durations);
      ft.expect(hz, closeTo(1000 / dMs, 1e-6));
      ft.expect(hz, greaterThan(0));
    },
  );
}
