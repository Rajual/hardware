import 'package:flutter_test/flutter_test.dart' as ft show expect, isTrue;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/entities/learning/failure_explanation.dart';
import 'package:hardware/domain/entities/learning/interpretation.dart';
import 'package:hardware/domain/rules/learning/interpretation_rules.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';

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
      ft.expect(
        _clean(LearningTexts.interpretation(i.key, values: i.values)),
        ft.isTrue,
      );
    },
  );

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3
  Glados(any.finite, _cfg).test(
    'Property 13: interpretLux e interpretGps son totales con texto válido',
    (v) {
      for (final i in [interpretLux(v), interpretGps(v)]) {
        ft.expect(_finiteValues(i), ft.isTrue);
        ft.expect(
          _clean(LearningTexts.interpretation(i.key, values: i.values)),
          ft.isTrue,
        );
      }
    },
  );

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3
  Glados(any.finite, _cfg).test(
    'Property 13: todas las claves producen texto no vacío para cualquier valor',
    (v) {
      for (final key in InterpretationKey.values) {
        ft.expect(
          _clean(LearningTexts.interpretation(key, values: [v])),
          ft.isTrue,
          reason: '$key',
        );
      }
    },
  );

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3
  Glados(any.choose(InterpretationKey.values), _cfg).test(
    'Property 13: interpretaciones inusuales tienen causa posible',
    (key) {
      if (key == InterpretationKey.waiting) return;
      ft.expect(
        _clean(LearningTexts.unusualCause(key)),
        ft.isTrue,
        reason: '$key',
      );
    },
  );

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3
  Glados(any.choose(ComponentId.values), _cfg).test(
    'Property 13: unidades y rangos existen para cada componente',
    (c) {
      ft.expect(_clean(LearningTexts.unitName(c)), ft.isTrue, reason: '$c');
      ft.expect(_clean(LearningTexts.rangeNote(c)), ft.isTrue, reason: '$c');
    },
  );

  // Feature: interactive-hardware-demos, Property 13: Interpretación total y catálogo completo
  // Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3
  test('Property 13: cada clave de enumeración tiene texto no vacío', () {
    for (final k in StepKey.values) {
      ft.expect(
        _clean(LearningTexts.stepInstruction(k)),
        ft.isTrue,
        reason: '$k',
      );
    }
    for (final k in FailureCause.values) {
      ft.expect(_clean(LearningTexts.failureCause(k)), ft.isTrue, reason: '$k');
    }
    for (final k in SuggestedAction.values) {
      ft.expect(_clean(LearningTexts.action(k)), ft.isTrue, reason: '$k');
    }
    for (final k in LightCategory.values) {
      ft.expect(
        _clean(LearningTexts.lightCategory(k)),
        ft.isTrue,
        reason: '$k',
      );
    }
    for (final k in AudioCategory.values) {
      ft.expect(
        _clean(LearningTexts.audioCategory(k)),
        ft.isTrue,
        reason: '$k',
      );
    }
    for (final k in Cardinal.values) {
      ft.expect(_clean(LearningTexts.cardinal(k)), ft.isTrue, reason: '$k');
    }
    for (final k in StepStatus.values) {
      ft.expect(_clean(LearningTexts.stepStatus(k)), ft.isTrue, reason: '$k');
    }
  });
}
