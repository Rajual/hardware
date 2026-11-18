import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/learning/sample_window.dart';

import '../../../support/generators/learning_generators.dart';

final _cfg = ExploreConfig(numRuns: 100);

/// Construye una ventana añadiendo muestras con marcas no decrecientes.
/// Los saltos se mezclan: pequeños (ms) y, ocasionalmente, grandes (segundos).
SampleWindow<int> _build(List<int> deltasMs) {
  var window = const SampleWindow<int>.empty();
  var micros = 0;
  for (var i = 0; i < deltasMs.length; i++) {
    final d = deltasMs[i];
    final jump = d == 39 ? 3000 : d; // salto grande poco frecuente
    micros += jump * 1000;
    window = window.append(
      i,
      kGeneratedEpoch.add(Duration(microseconds: micros)),
    );
  }
  return window;
}

void main() {
  // Feature: interactive-hardware-demos, Property 17: Invariantes de la ventana de muestras
  // Validates: Requirements 8.2, 8.3, 8.4, 14.7
  Glados(
    any.windowDeltas,
    _cfg,
  ).test('Property 17: invariantes de la ventana de muestras', (deltas) {
    var window = const SampleWindow<int>.empty();
    var micros = 0;
    for (var i = 0; i < deltas.length; i++) {
      final d = deltas[i];
      micros += (d == 39 ? 3000 : d) * 1000;
      final at = kGeneratedEpoch.add(Duration(microseconds: micros));
      window = window.append(i, at);

      final items = window.items;
      ft.expect(items.length <= SampleWindow.maxSamples, isTrue);
      ft.expect(
        items.last.at.difference(items.first.at) <= SampleWindow.span,
        isTrue,
      );
      // Orden de llegada conservado (índices crecientes, marcas no decrecientes).
      for (var j = 1; j < items.length; j++) {
        ft.expect(items[j].value > items[j - 1].value, isTrue);
        ft.expect(items[j].at.isBefore(items[j - 1].at), isFalse);
      }
      // La última muestra añadida siempre está retenida.
      ft.expect(items.last.value, i);
      ft.expect(items.last.at, at);
    }
  });

  // Feature: interactive-hardware-demos, Property 18: Las muestras fuera de orden se descartan
  // Validates: Requirements 8.5
  Glados2(any.windowDeltas, any.intInRange(1, 5000), _cfg).test(
    'Property 18: las muestras fuera de orden se descartan',
    (deltas, lateMs) {
      final window = _build(deltas);
      if (window.isEmpty) return;
      final late = window.items.last.at.subtract(
        Duration(milliseconds: lateMs),
      );

      final once = window.append(-1, late);
      ft.expect(identical(once, window), isTrue);
      ft.expect(once, window);
      ft.expect(once.version, window.version);
      ft.expect(once.items, window.items);

      final twice = once.append(-1, late);
      ft.expect(twice, once);
    },
  );
}
