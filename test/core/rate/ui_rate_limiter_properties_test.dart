import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/rate/ui_rate_limiter.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  // Feature: native-hardware-showcase-app, Property 25: Limitación de frecuencia de la interfaz
  // Validates: Requirements 13.6, 16.5
  Glados(any.list(any.intInRange(0, 60000)), _cfg).test(
    'Property 25: máximo 30 muestras por ventana de 1 s y se conserva el orden',
    (deltasMicros) {
      var t = 0;
      final samples = <Timestamped<int>>[];
      for (var i = 0; i < deltasMicros.length; i++) {
        t += deltasMicros[i]; // no decreciente
        samples.add(
          Timestamped(i, DateTime.fromMicrosecondsSinceEpoch(t, isUtc: true)),
        );
      }

      final emitted = UiRateLimiter<int>().accept(samples);

      // Orden preservado (índices estrictamente crecientes).
      for (var i = 1; i < emitted.length; i++) {
        ft.expect(emitted[i].value > emitted[i - 1].value, isTrue);
      }

      // A lo sumo 30 emisiones en cualquier ventana cerrada de 1 s.
      final times = emitted
          .map((e) => e.timestamp.microsecondsSinceEpoch)
          .toList();
      for (var i = 0; i < times.length; i++) {
        var count = 0;
        for (var j = i; j < times.length; j++) {
          if (times[j] - times[i] <= 1000000) count++;
        }
        ft.expect(count <= 30, isTrue);
      }
    },
  );
}
