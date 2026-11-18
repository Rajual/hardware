import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/logging/secure_logger.dart';
import 'package:hardware/domain/entities/learning/failure_explanation.dart';
import 'package:hardware/domain/failures/hardware_failure.dart';
import 'package:hardware/domain/rules/learning/failure_rules.dart';

final _cfg = ExploreConfig(numRuns: 100);

const _subtypeCount = 10;

/// Construye un fallo de cada subtipo (índice 0..9) con [message].
HardwareFailure _failure(int index, String message) => switch (index) {
  0 => PermissionFailure(message),
  1 => UnsupportedFailure(message),
  2 => TimeoutFailure(message),
  3 => CancelledFailure(message),
  4 => LockedOutFailure(message, permanent: true),
  5 => LockedOutFailure(message, permanent: false),
  6 => NotEnrolledFailure(message),
  7 => DeviceBusyFailure(message),
  8 => IoFailure(message),
  _ => UnknownFailure(message),
};

String _hex(int v) => v.toRadixString(16).padLeft(2, '0');

/// Valores sensibles de formato conocido derivados de códigos enteros.
String _coordinate(int code) {
  final lat = 1 + code % 89;
  final frac = 1000 + (code * 7919) % 9000;
  return '$lat.${frac}7';
}

String _ip(int code) =>
    '${1 + code % 254}.${(code ~/ 3) % 256}.${(code ~/ 7) % 256}.'
    '${1 + (code ~/ 11) % 254}';

String _mac(int code) => List.generate(
  6,
  (i) => _hex((code * (i + 3) + i * 37) % 256),
).join(':');

String _ssid(int code) => 'Red${code}Casa';

void main() {
  // Feature: interactive-hardware-demos, Property 15: El explicador de fallos es total y distingue subtipos
  // Validates: Requirements 7.1, 7.2, 7.3, 7.4, 7.5
  Glados2(any.intInRange(0, _subtypeCount), any.letters, _cfg).test(
    'Property 15: causa y al menos una acción para cualquier fallo',
    (index, message) {
      final e = explainFailure(_failure(index, message));
      ft.expect(e.actions.isNotEmpty, isTrue);
      if (index == 0) {
        ft.expect(e.cause, FailureCause.permissionDenied);
        ft.expect(e.actions, contains(SuggestedAction.retry));
        ft.expect(e.actions, contains(SuggestedAction.openSettings));
      }
      if (index == 1) {
        ft.expect(e.cause, FailureCause.unsupported);
        ft.expect(e.actions, isNot(contains(SuggestedAction.retry)));
      }
    },
  );

  // Feature: interactive-hardware-demos, Property 15: El explicador de fallos es total y distingue subtipos
  // Validates: Requirements 7.1, 7.5
  Glados3(
    any.intInRange(0, _subtypeCount),
    any.intInRange(0, _subtypeCount),
    any.letters,
    _cfg,
  ).test('Property 15: subtipos distintos producen causas distintas', (
    a,
    b,
    message,
  ) {
    final ca = explainFailure(_failure(a, message)).cause;
    final cb = explainFailure(_failure(b, message)).cause;
    if (a == b) {
      ft.expect(ca, cb);
    } else {
      ft.expect(ca, isNot(cb));
    }
  });

  // Feature: interactive-hardware-demos, Property 16: El detalle técnico visible no contiene datos sensibles
  // Validates: Requirements 7.8, 17.2
  Glados3(
    any.intInRange(0, _subtypeCount),
    any.intInRange(0, 1 << 20),
    any.letters,
    _cfg,
  ).test('Property 16: el detalle técnico enmascarado no contiene datos '
      'sensibles', (index, code, prefix) {
    final coord = _coordinate(code);
    final ip = _ip(code);
    final mac = _mac(code);
    final ssid = _ssid(code);
    final message =
        '$prefix fallo en lat $coord, host $ip, mac $mac, SSID=$ssid fin';
    final failure = _failure(index, message);

    // La explicación no incluye el mensaje.
    final explanation = explainFailure(failure);
    ft.expect(explanation.toString().contains(coord), isFalse);

    final detail = SecureLogger.mask(failure.message, const []);
    ft.expect(detail.contains(coord), isFalse);
    ft.expect(detail.contains(ip), isFalse);
    ft.expect(detail.toLowerCase().contains(mac.toLowerCase()), isFalse);
    ft.expect(detail.contains(ssid), isFalse);
  });
}
