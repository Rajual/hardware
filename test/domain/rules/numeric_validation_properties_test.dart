import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/sensor/sensor_display.dart';
import 'package:hardware/features/accelerometer/domain/chart_mapping.dart';
import 'package:hardware/features/audio/domain/audio_rules.dart';
import 'package:hardware/features/battery/domain/battery_rules.dart';
import 'package:hardware/features/camera/domain/camera_rules.dart';
import 'package:hardware/features/gps/domain/gps_rules.dart';
import 'package:hardware/features/home/domain/layout.dart';
import 'package:hardware/features/magnetometer/domain/magnetometer_service.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  // Feature: native-hardware-showcase-app, Property 3: La distribución depende del ancho
  // Validates: Requirements 1.8
  Glados(any.doubleInRange(0, 5000), _cfg).test(
    'Property 3: layoutFor es compact sii width < 600',
    (width) {
      final kind = layoutFor(width);
      ft.expect(kind == LayoutKind.compact, width < 600);
      ft.expect(kind == LayoutKind.wide, width >= 600);
    },
  );

  // Feature: native-hardware-showcase-app, Property 8: Formato de ejes con dos decimales
  // Validates: Requirements 4.2, 7.3
  Glados(any.doubleInRange(-1e6, 1e6), _cfg).test(
    'Property 8: formatAxis produce dos decimales y error < 0.0051',
    (value) {
      final text = formatAxis(value);
      ft.expect(RegExp(r'^-?\d+\.\d{2}$').hasMatch(text), isTrue);
      ft.expect((double.parse(text) - value).abs(), lessThan(0.0051));
    },
  );

  // Feature: native-hardware-showcase-app, Property 9: El desplazamiento del indicador es proporcional y limitado
  // Validates: Requirements 4.3
  Glados3(
    any.doubleInRange(-100, 100),
    any.doubleInRange(-100, 100),
    any.doubleInRange(-100, 100),
    _cfg,
  ).test(
    'Property 9: indicatorOffset está acotado, es monótono y satura en el borde',
    (x, y, delta) {
      const range = 10.0;
      const radius = 50.0;
      final o = indicatorOffset(x, y, range, radius);
      ft.expect(o.dx.abs(), lessThanOrEqualTo(radius));
      ft.expect(o.dy.abs(), lessThanOrEqualTo(radius));

      final d = delta.abs();
      final bigger = indicatorOffset(x + d, y + d, range, radius);
      ft.expect(bigger.dx, greaterThanOrEqualTo(o.dx));
      ft.expect(bigger.dy, greaterThanOrEqualTo(o.dy));

      if (x >= range) ft.expect(o.dx, radius);
      if (x <= -range) ft.expect(o.dx, -radius);
      if (y >= range) ft.expect(o.dy, radius);
      if (y <= -range) ft.expect(o.dy, -radius);
    },
  );

  // Feature: native-hardware-showcase-app, Property 10: Validación de coordenadas y filtro de distancia
  // Validates: Requirements 5.2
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

  // Feature: native-hardware-showcase-app, Property 10: Validación de coordenadas y filtro de distancia
  // Validates: Requirements 5.5
  Glados(any.intInRange(-5000, 5000), _cfg).test(
    'Property 10b: clampDistanceFilter queda en [0,1000] y conserva el rango',
    (meters) {
      final r = clampDistanceFilter(meters);
      ft.expect(r, inInclusiveRange(0, 1000));
      if (meters >= 0 && meters <= 1000) ft.expect(r, meters);
    },
  );

  // Feature: native-hardware-showcase-app, Property 12: Límite de duración de grabación
  // Validates: Requirements 6.6, 9.6
  Glados2(any.intInRange(0, 600), any.intInRange(0, 600), _cfg).test(
    'Property 12: shouldStopRecording sii elapsed >= limit',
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

  // Feature: native-hardware-showcase-app, Property 13: El zoom se mantiene en el rango de la cámara
  // Validates: Requirements 6.8
  Glados3(
    any.doubleInRange(-50, 50),
    any.doubleInRange(-20, 20),
    any.doubleInRange(0, 20),
    _cfg,
  ).test(
    'Property 13: clampZoom devuelve valor en [min,max] y conserva el rango',
    (value, min, span) {
      final max = min + span;
      final r = clampZoom(value, min, max);
      ft.expect(r, inInclusiveRange(min, max));
      if (value >= min && value <= max) ft.expect(r, value);
    },
  );

  // Feature: native-hardware-showcase-app, Property 14: La orientación de la brújula está en 0–359
  // Validates: Requirements 7.4
  Glados2(
    any.doubleInRange(-1000, 1000),
    any.doubleInRange(-1000, 1000),
    _cfg,
  ).test('Property 14: compassDegrees es un entero en 0..359', (x, y) {
    ft.expect(compassDegrees(x, y), inInclusiveRange(0, 359));
  });

  // Feature: native-hardware-showcase-app, Property 17: Validadores de longitud
  // Validates: Requirements 8.12, 10.4, 10.5
  Glados3(
    any.lowercaseLetters,
    any.intInRange(0, 30),
    any.intInRange(0, 30),
    _cfg,
  ).test('Property 17: validateLength sii min <= length <= max', (
    text,
    min,
    max,
  ) {
    ft.expect(
      validateLength(text, min, max),
      min <= text.length && text.length <= max,
    );
  });

  // Feature: native-hardware-showcase-app, Property 18: Normalización de nivel de audio y de batería
  // Validates: Requirements 9.1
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

  // Feature: native-hardware-showcase-app, Property 18: Normalización de nivel de audio y de batería
  // Validates: Requirements 10.1
  Glados(any.intInRange(-500, 500), _cfg).test(
    'Property 18b: normalizeBattery queda en [0,100] y conserva el rango',
    (value) {
      final r = normalizeBattery(value);
      ft.expect(r, inInclusiveRange(0, 100));
      if (value >= 0 && value <= 100) ft.expect(r, value);
    },
  );
}
