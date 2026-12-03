import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/features/light_sensor/domain/light_rules.dart';

final _cfg = ExploreConfig(numRuns: 100);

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
  Glados(any.lux, _cfg).test(
    'classifyLux respeta los umbrales para lux finito no negativo',
    (lux) {
      final expected = lux < kDarkLuxThreshold
          ? LightCategory.dark
          : lux < kBrightLuxThreshold
          ? LightCategory.indoor
          : LightCategory.bright;
      ft.expect(classifyLux(lux), expected);
    },
  );

  Glados2(any.lux, any.lux, _cfg).test(
    'classifyLux es monótono (a <= b implica rango(a) <= rango(b))',
    (x, y) {
      final a = x < y ? x : y;
      final b = x < y ? y : x;
      ft.expect(_rank(classifyLux(a)!) <= _rank(classifyLux(b)!), isTrue);
    },
  );

  Glados(any.lux, _cfg).test(
    'classifyLux devuelve lectura inválida para negativos',
    (lux) {
      ft.expect(classifyLux(-(lux + 0.001)), isNull);
    },
  );

  test(
    'classifyLux devuelve lectura inválida para no finitos',
    () {
      ft.expect(classifyLux(double.nan), isNull);
      ft.expect(classifyLux(double.infinity), isNull);
      ft.expect(classifyLux(double.negativeInfinity), isNull);
    },
  );

}
