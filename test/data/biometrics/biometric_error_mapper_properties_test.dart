import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/biometrics/data/biometric_error_mapper.dart';
import 'package:hardware/features/biometrics/data/real_biometric_service.dart';
import 'package:local_auth/local_auth.dart';

final _cfg = ExploreConfig(numRuns: 100);

class _FakeAuth implements LocalAuthentication {
  _FakeAuth({this.error, this.answer = false});

  final Object? error;
  final bool answer;

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #authenticate) {
      if (error != null) return Future<bool>.error(error!);
      return Future<bool>.value(answer);
    }
    return super.noSuchMethod(invocation);
  }
}

extension _AnyCode on Any {
  Generator<LocalAuthExceptionCode> get authCode =>
      choose(LocalAuthExceptionCode.values);
}

bool _isBiometricFailure(HardwareFailure f) => switch (f) {
  NotEnrolledFailure() ||
  LockedOutFailure() ||
  CancelledFailure() ||
  TimeoutFailure() ||
  UnsupportedFailure() ||
  DeviceBusyFailure() ||
  IoFailure() ||
  UnknownFailure() => true,
  PermissionFailure() => false,
};

void main() {
  // Feature: native-hardware-showcase-app, Property 7: Mapeo de errores de biometría a fallos tipados
  // Validates: Requirements 3.4, 3.5, 3.6, 3.7, 14.5
  Glados(any.authCode, _cfg).test(
    'Property 7: todo código de local_auth produce un fallo del conjunto cerrado',
    (code) {
      final failure = mapLocalAuthCode(code);
      ft.expect(_isBiometricFailure(failure), isTrue);
      ft.expect(failure.message, isNotEmpty);

      switch (code) {
        case LocalAuthExceptionCode.biometricLockout:
          ft.expect(failure, isA<LockedOutFailure>());
          ft.expect((failure as LockedOutFailure).permanent, isTrue);
        case LocalAuthExceptionCode.temporaryLockout:
          ft.expect(failure, isA<LockedOutFailure>());
          ft.expect((failure as LockedOutFailure).permanent, isFalse);
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noCredentialsSet:
          ft.expect(failure, isA<NotEnrolledFailure>());
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.userRequestedFallback:
          ft.expect(failure, isA<CancelledFailure>());
        case LocalAuthExceptionCode.timeout:
          ft.expect(failure, isA<TimeoutFailure>());
        case LocalAuthExceptionCode.noBiometricHardware:
          ft.expect(failure, isA<UnsupportedFailure>());
        default:
          break;
      }
    },
  );

  // Feature: native-hardware-showcase-app, Property 7: Mapeo de errores de biometría a fallos tipados
  // Validates: Requirements 3.4, 3.5, 3.6, 3.7, 14.5
  Glados2(any.authCode, any.letterOrDigits, _cfg).test(
    'Property 7: authenticate expone solo un fallo tipado, sin propagar la excepción',
    (code, description) async {
      final auth = _FakeAuth(error: LocalAuthException(code: code, description: description));

      final result = await RealBiometricService(
        auth: auth,
      ).authenticate(reason: 'test');

      ft.expect(result.isLeft(), isTrue);
      result.match(
        (f) {
          ft.expect(f, equals(mapLocalAuthCode(code)));
          // El mensaje no filtra la descripción cruda del plugin.
          if (description.length > 3) {
            ft.expect(f.message.contains(description), isFalse);
          }
        },
        (_) => fail('se esperaba un fallo'),
      );
    },
  );

  // Feature: native-hardware-showcase-app, Property 7: Mapeo de errores de biometría a fallos tipados
  // Validates: Requirements 3.4, 3.5, 3.6, 3.7, 14.5
  Glados(any.letterOrDigits, _cfg).test(
    'Property 7: errores no de local_auth también se mapean a fallos tipados',
    (text) {
      ft.expect(
        mapBiometricError(MissingPluginException(text)),
        isA<UnsupportedFailure>(),
      );
      ft.expect(mapBiometricError(StateError(text)), isA<UnknownFailure>());
    },
  );

  // Feature: native-hardware-showcase-app, Property 7: Mapeo de errores de biometría a fallos tipados
  // Validates: Requirements 3.4, 3.5, 3.6, 3.7, 14.5
  Glados(any.bool, _cfg).test(
    'Property 7: authenticate exitoso solo expone un bool',
    (ok) async {
      final auth = _FakeAuth(answer: ok);

      final result = await RealBiometricService(
        auth: auth,
      ).authenticate(reason: 'test');

      ft.expect(result.isRight(), isTrue);
      result.match((_) => fail('no esperado'), (v) => ft.expect(v, ok));
    },
  );
}
