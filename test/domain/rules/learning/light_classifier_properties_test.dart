import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/learning/interpretation.dart';
import 'package:hardware/domain/rules/learning/challenge_engine.dart';
import 'package:hardware/domain/rules/learning/learning_constants.dart';
import 'package:hardware/domain/rules/learning/light_rules.dart';

final _cfg = ExploreConfig(numRuns: 100);
final _at = DateTime(2024);

extension _LuxGenerators on Any {
  Generator<double> get lux => doubleInRange(0, 3000);

  /// Lecturas con mayor probabilidad de caer en oscuro y de ser inválidas.
  Generator<double> get luxReading =>
      choose<double>([
        0,
        5,
        9.99,
        10,
        500,
        999.99,
        1000,
        2500,
        -1,
        double.nan,
        double.infinity,
      ]).bind(
        (fixed) => doubleInRange(
          0,
          3,
        ).bind((p) => doubleInRange(-5, 3000).map((r) => p < 2 ? fixed : r)),
      );
}

int _rank(LightCategory c) => c.index;

void main() {
  // Feature: interactive-hardware-demos, Property 11: Clasificadores de escala totales y monótonos
  // Validates: Requirements 4.1, 4.2, 4.3
  Glados(any.lux, _cfg).test(
    'Property 11: classifyLux respeta los umbrales para lux finito no negativo',
    (lux) {
      final expected = lux < kDarkLuxThreshold
          ? LightCategory.dark
          : lux < kBrightLuxThreshold
          ? LightCategory.indoor
          : LightCategory.bright;
      ft.expect(classifyLux(lux), expected);
    },
  );

  // Feature: interactive-hardware-demos, Property 11: Clasificadores de escala totales y monótonos
  // Validates: Requirements 4.1, 4.2, 4.3
  Glados2(any.lux, any.lux, _cfg).test(
    'Property 11: classifyLux es monótono (a <= b implica rango(a) <= rango(b))',
    (x, y) {
      final a = x < y ? x : y;
      final b = x < y ? y : x;
      ft.expect(_rank(classifyLux(a)!) <= _rank(classifyLux(b)!), isTrue);
    },
  );

  // Feature: interactive-hardware-demos, Property 11: Clasificadores de escala totales y monótonos
  // Validates: Requirements 4.3
  Glados(any.lux, _cfg).test(
    'Property 11: classifyLux devuelve lectura inválida para negativos',
    (lux) {
      ft.expect(classifyLux(-(lux + 0.001)), isNull);
    },
  );

  test(
    'Property 11: classifyLux devuelve lectura inválida para no finitos',
    () {
      ft.expect(classifyLux(double.nan), isNull);
      ft.expect(classifyLux(double.infinity), isNull);
      ft.expect(classifyLux(double.negativeInfinity), isNull);
    },
  );

  // Feature: interactive-hardware-demos, Property 12: Detectores de tapar y destapar
  // Validates: Requirements 4.4, 4.5
  Glados(any.list(any.luxReading), _cfg).test(
    'Property 12: CoverDetector completa sii hay un valor oscuro con caída >= 80 % '
    'respecto de la base',
    (readings) {
      double? base;
      var expected = false;
      for (final r in readings) {
        if (classifyLux(r) == null) continue;
        if (base == null) {
          base = r;
          continue;
        }
        if (classifyLux(r) == LightCategory.dark &&
            r <= base * (1 - kCoverDropRatio)) {
          expected = true;
          break;
        }
      }

      StepDetector<double> detector = const CoverDetector();
      var done = false;
      for (final r in readings) {
        final step = detector.advance(r, _at);
        detector = step.next;
        done = step.done;
        if (done) break;
      }
      ft.expect(done, expected);
    },
  );

  // Feature: interactive-hardware-demos, Property 12: Detectores de tapar y destapar
  // Validates: Requirements 4.5
  Glados(any.list(any.luxReading), _cfg).test(
    'Property 12: UncoverDetector completa sii aparece una lectura válida no oscura',
    (readings) {
      final expected = readings.any((r) {
        final c = classifyLux(r);
        return c != null && c != LightCategory.dark;
      });

      StepDetector<double> detector = const UncoverDetector();
      var done = false;
      for (final r in readings) {
        final step = detector.advance(r, _at);
        detector = step.next;
        done = step.done;
        if (done) break;
      }
      ft.expect(done, expected);
    },
  );
}
