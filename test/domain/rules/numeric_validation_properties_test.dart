import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/sensor/sensor_display.dart';
import 'package:hardware/features/audio/domain/audio_rules.dart';
import 'package:hardware/features/battery/domain/battery_rules.dart';
import 'package:hardware/features/camera/domain/camera_rules.dart';
import 'package:hardware/features/gps/domain/gps_rules.dart';
import 'package:hardware/features/home/domain/layout.dart';
import 'package:hardware/features/magnetometer/domain/magnetometer_service.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  Glados(any.doubleInRange(0, 5000), _cfg).test(
    'layoutFor es compact sii width < 600',
    (width) {
      final kind = layoutFor(width);
      ft.expect(kind == LayoutKind.compact, width < 600);
      ft.expect(kind == LayoutKind.wide, width >= 600);
    },
  );

  Glados(any.doubleInRange(-1e6, 1e6), _cfg).test(
    'formatAxis produce dos decimales y error < 0.0051',
    (value) {
      final text = formatAxis(value);
      ft.expect(RegExp(r'^-?\d+\.\d{2}$').hasMatch(text), isTrue);
      ft.expect((double.parse(text) - value).abs(), lessThan(0.0051));
    },
  );

  Glados2(
    any.doubleInRange(-400, 400),
    any.doubleInRange(-400, 400),
    _cfg,
  ).test(
    'Property 10a: validateCoordinates sii lat∈[-90,90] y lon∈[-180,180]',
    (lat, lon) {
      ft.expect(
        validateCoordinates(lat, lon),
        lat >= -90 && lat <= 90 && lon >= -180 && lon <= 180,
      );
    },
  );

  Glados(any.intInRange(-5000, 5000), _cfg).test(
    'Property 10b: clampDistanceFilter queda en [0,1000] y conserva el rango',
    (meters) {
      final r = clampDistanceFilter(meters);
      ft.expect(r, inInclusiveRange(0, 1000));
      if (meters >= 0 && meters <= 1000) ft.expect(r, meters);
    },
  );

  Glados2(any.intInRange(0, 600), any.intInRange(0, 600), _cfg).test(
    'shouldStopRecording sii elapsed >= limit',
    (elapsed, limit) {
      ft.expect(
        shouldStopRecording(
          Duration(seconds: elapsed),
          Duration(seconds: limit),
        ),
        elapsed >= limit,
      );
    },
  );

  Glados3(
    any.doubleInRange(-50, 50),
    any.doubleInRange(-20, 20),
    any.doubleInRange(0, 20),
    _cfg,
  ).test(
    'clampZoom devuelve valor en [min,max] y conserva el rango',
    (value, min, span) {
      final max = min + span;
      final r = clampZoom(value, min, max);
      ft.expect(r, inInclusiveRange(min, max));
      if (value >= min && value <= max) ft.expect(r, value);
    },
  );

  Glados2(
    any.doubleInRange(-1000, 1000),
    any.doubleInRange(-1000, 1000),
    _cfg,
  ).test('compassDegrees es un entero en 0..359', (x, y) {
    ft.expect(compassDegrees(x, y), inInclusiveRange(0, 359));
  });

  Glados3(
    any.lowercaseLetters,
    any.intInRange(0, 30),
    any.intInRange(0, 30),
    _cfg,
  ).test('validateLength sii min <= length <= max', (
    text,
    min,
    max,
  ) {
    ft.expect(
      validateLength(text, min, max),
      min <= text.length && text.length <= max,
    );
  });

  Glados(any.doubleInRange(-500, 500), _cfg).test(
    'Property 18a: normalizeDb queda en [-160,0] con un decimal y conserva el rango',
    (value) {
      final r = normalizeDb(value);
      ft.expect(r, inInclusiveRange(-160.0, 0.0));
      ft.expect(((r * 10) - (r * 10).roundToDouble()).abs(), lessThan(1e-9));
      if (value >= -160 && value <= 0) {
        ft.expect((r - value).abs(), lessThanOrEqualTo(0.05 + 1e-9));
      }
    },
  );

  Glados(any.intInRange(-500, 500), _cfg).test(
    'Property 18b: normalizeBattery queda en [0,100] y conserva el rango',
    (value) {
      final r = normalizeBattery(value);
      ft.expect(r, inInclusiveRange(0, 100));
      if (value >= 0 && value <= 100) ft.expect(r, value);
    },
  );
}
