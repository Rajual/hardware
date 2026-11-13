import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/logging/secure_logger.dart';
import 'package:hardware/domain/entities/sensitive_value.dart';

final _cfg = ExploreConfig(numRuns: 100);

bool _leaks(String output, String raw) =>
    output.toLowerCase().contains(raw.toLowerCase());

void main() {
  // Feature: native-hardware-showcase-app, Property 26: El registro seguro no filtra datos sensibles
  // Validates: Requirements 8.17, 14.1, 16.6
  Glados3(any.letterOrDigits, any.letterOrDigits, any.letterOrDigits, _cfg)
      .test(
    'Property 26: mask elimina el valor sensible (id/SSID/NFC) del mensaje',
    (prefix, body, suffix) {
      final raw = 'v$body'; // no vacío
      final message = '$prefix $raw $suffix|${raw.toUpperCase()}';

      final out = SecureLogger.mask(message, [SensitiveValue(raw)]);

      ft.expect(_leaks(out, raw), isFalse);
    },
  );

  // Feature: native-hardware-showcase-app, Property 26: El registro seguro no filtra datos sensibles
  // Validates: Requirements 8.17, 14.1, 16.6
  Glados3(
    any.doubleInRange(-180, 180),
    any.doubleInRange(-180, 180),
    any.intInRange(0, 256),
    _cfg,
  ).test(
    'Property 26: mask elimina coordenadas e IP incrustadas en el mensaje',
    (lat, lon, octet) {
      final coords = '$lat,$lon';
      final ip = '192.168.$octet.${octet ~/ 2}';
      final message = 'pos=$coords ip=$ip fin';

      final out = SecureLogger.mask(
        message,
        [SensitiveValue(coords), SensitiveValue(ip)],
      );

      ft.expect(_leaks(out, coords), isFalse);
      ft.expect(_leaks(out, ip), isFalse);
    },
  );

  // Feature: native-hardware-showcase-app, Property 26: El registro seguro no filtra datos sensibles
  // Validates: Requirements 8.17, 14.1, 16.6
  Glados2(any.letterOrDigits, any.letterOrDigits, _cfg).test(
    'Property 26: valores solapados o repetidos tampoco se filtran',
    (a, b) {
      final v1 = 'x$a$b';
      final v2 = 'x$a'; // prefijo de v1
      final v3 = '$a$b'; // sufijo de v1
      final message = '$v1 $v2 $v3 $v1$v1';
      final values = [v1, v2, v3].map(SensitiveValue.new).toList();

      final out = SecureLogger.mask(message, values);

      for (final v in [v1, v2, v3]) {
        ft.expect(_leaks(out, v), isFalse, reason: 'filtró "$v" en "$out"');
      }
    },
  );
}
