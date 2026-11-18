import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/rules/learning/chart_mapping.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  // Feature: interactive-hardware-demos, Property 19: Los mapeos de visualización permanecen dentro de sus límites
  // Validates: Requirements 8.9, 9.4
  Glados3(
    any.doubleInRange(-1e6, 1e6),
    any.doubleInRange(-1e6, 1e6),
    any.doubleInRange(0.001, 1e6),
    _cfg,
  ).test(
    'Property 19: valueToFraction está en [0, 1]',
    (value, min, span) {
      final f = valueToFraction(value, min, min + span);
      ft.expect(f, greaterThanOrEqualTo(0.0));
      ft.expect(f, lessThanOrEqualTo(1.0));
    },
  );

  // Feature: interactive-hardware-demos, Property 19: Los mapeos de visualización permanecen dentro de sus límites
  // Validates: Requirements 8.9, 9.4
  Glados3(
    any.doubleInRange(-1e6, 1e6),
    any.doubleInRange(-1e6, 1e6),
    any.doubleInRange(0.001, 1e6),
    _cfg,
  ).test(
    'Property 19: valueToFraction es monótona no decreciente',
    (a, b, span) {
      const min = -500.0;
      final max = min + span;
      final lo = math.min(a, b);
      final hi = math.max(a, b);
      ft.expect(
        valueToFraction(hi, min, max),
        greaterThanOrEqualTo(valueToFraction(lo, min, max)),
      );
    },
  );

  // Feature: interactive-hardware-demos, Property 19: Los mapeos de visualización permanecen dentro de sus límites
  // Validates: Requirements 9.1
  Glados3(
    any.doubleInRange(-100, 100),
    any.doubleInRange(-100, 100),
    any.doubleInRange(0.1, 50),
    _cfg,
  ).test(
    'Property 19: bubbleRadiusFraction tiene magnitud <= 1 y conserva la dirección',
    (x, y, range) {
      final o = bubbleRadiusFraction(x, y, range);
      final magnitude = math.sqrt(o.dx * o.dx + o.dy * o.dy);
      ft.expect(magnitude, lessThanOrEqualTo(1.0 + 1e-9));

      // Los signos del vector de entrada se conservan siempre.
      if (x.abs() > 1e-9) ft.expect(o.dx * x, greaterThanOrEqualTo(0.0));
      if (y.abs() > 1e-9) ft.expect(o.dy * y, greaterThanOrEqualTo(0.0));

      // Dentro del rango no hay saturación por eje: dirección idéntica
      // (producto cruzado nulo, producto escalar no negativo).
      if (x.abs() <= range && y.abs() <= range) {
        final cross = o.dx * y - o.dy * x;
        final scale = (x.abs() + y.abs()) + 1;
        ft.expect(cross.abs() / scale, lessThan(1e-9));
        ft.expect(o.dx * x + o.dy * y, greaterThanOrEqualTo(-1e-9));
      }
    },
  );
}
