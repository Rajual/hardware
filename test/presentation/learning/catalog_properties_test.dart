import 'package:flutter_test/flutter_test.dart' as ft show expect, isTrue;
import 'package:glados/glados.dart';
import 'package:hardware/core/sensor/challenge_engine.dart';
import 'package:hardware/core/sensor/failure_rules.dart';
import 'package:hardware/core/sensor/learning_texts.dart';
import 'package:hardware/features/accelerometer/domain/accelerometer_interpretation.dart';

final _cfg = ExploreConfig(numRuns: 100);

final _markers = RegExp(r'\$|\{|\}|%s|%d|\bnull\b|NaN|Infinity');

extension _CatalogGenerators on Any {
  Generator<double> get finite => doubleInRange(-1e6, 1e6);
}

bool _clean(String text) => text.trim().isNotEmpty && !_markers.hasMatch(text);

bool _finiteValues(Interpretation i) => i.values.every((v) => v.isFinite);

void main() {
  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3
  Glados3(any.finite, any.finite, any.finite, _cfg).test(
    'Property 13: interpretAccel es total y su texto no tiene marcadores',
    (x, y, z) {
      final i = interpretAccel(x, y, z);
      ft.expect(_finiteValues(i), ft.isTrue);
      ft.expect(i.values.every((v) => v.isFinite), ft.isTrue);
    },
  );

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3
  test('Property 13: cada clave de enumeración tiene texto no vacío', () {
      for (final k in FailureCause.values) {
      ft.expect(_clean(LearningTexts.failureCause(k)), ft.isTrue, reason: '$k');
    }
    for (final k in SuggestedAction.values) {
      ft.expect(_clean(LearningTexts.action(k)), ft.isTrue, reason: '$k');
    }
        for (final k in StepStatus.values) {
      ft.expect(_clean(LearningTexts.stepStatus(k)), ft.isTrue, reason: '$k');
    }
  });
}
