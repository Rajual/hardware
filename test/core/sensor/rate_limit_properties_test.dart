import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/sensor/ui_rate_limiter.dart';

final _cfg = ExploreConfig(numRuns: 100);

void _check(int maxPerSecond, List<int> deltasMicros) {
  var t = 0;
  final samples = <Timestamped<int>>[];
  for (var i = 0; i < deltasMicros.length; i++) {
    t += deltasMicros[i]; // marcas no decrecientes
    samples.add(
      Timestamped(i, DateTime.fromMicrosecondsSinceEpoch(t, isUtc: true)),
    );
  }

  final emitted = UiRateLimiter<int>(maxPerSecond: maxPerSecond).accept(samples);

  // Orden preservado.
  for (var i = 1; i < emitted.length; i++) {
    ft.expect(emitted[i].value > emitted[i - 1].value, isTrue);
  }

  // A lo sumo `maxPerSecond` emisiones en cualquier ventana cerrada de 1 s.
  final times = emitted
      .map((e) => e.timestamp.microsecondsSinceEpoch)
      .toList();
  for (var i = 0; i < times.length; i++) {
    var count = 0;
    for (var j = i; j < times.length; j++) {
      if (times[j] - times[i] <= 1000000) count++;
    }
    ft.expect(count <= maxPerSecond, isTrue);
  }
}

void main() {
  Glados(any.list(any.intInRange(0, 300000)), _cfg).test(
    'máximo 1 emisión por ventana de 1 s',
    (deltas) => _check(1, deltas),
  );

  Glados(any.list(any.intInRange(0, 40000)), _cfg).test(
    'máximo 15 emisiones por ventana de 1 s',
    (deltas) => _check(15, deltas),
  );
}
