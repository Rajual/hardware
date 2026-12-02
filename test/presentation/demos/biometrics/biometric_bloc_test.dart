import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/biometrics/domain/biometric_capability.dart';
import 'package:hardware/features/biometrics/domain/biometric_service.dart';
import 'package:hardware/features/biometrics/presentation/bloc/biometric_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockBiometricService extends Mock implements BiometricService {}

void main() {
  late _MockBiometricService service;

  const capability = BiometricCapability(
    supported: true,
    enrolled: {BiometricKind.fingerprint},
  );

  setUp(() {
    service = _MockBiometricService();
  });

  BiometricBloc build() => BiometricBloc(service: service);

  void stubAuth(Result<bool> result) {
    when(
      () => service.authenticate(
        reason: any(named: 'reason'),
        biometricOnly: any(named: 'biometricOnly'),
      ),
    ).thenAnswer((_) async => result);
  }

  group('BiometricStarted', () {
    blocTest<BiometricBloc, BiometricState>(
      'éxito: emite Loading y Ready con la capacidad',
      build: () {
        when(
          () => service.queryCapability(),
        ).thenAnswer((_) async => right(capability));
        return build();
      },
      act: (bloc) => bloc.add(const BiometricStarted()),
      expect: () => [
        const BiometricLoading(),
        const BiometricReady(capability),
      ],
    );

    blocTest<BiometricBloc, BiometricState>(
      'fallo tipado: emite BiometricFailureState',
      build: () {
        when(
          () => service.queryCapability(),
        ).thenAnswer((_) async => left(const UnsupportedFailure('sin sensor')));
        return build();
      },
      act: (bloc) => bloc.add(const BiometricStarted()),
      expect: () => [
        const BiometricLoading(),
        const BiometricFailureState(UnsupportedFailure('sin sensor')),
      ],
    );
  });

  group('BiometricAuthRequested', () {
    blocTest<BiometricBloc, BiometricState>(
      'éxito: emite Authenticating y Result(success: true)',
      build: () {
        stubAuth(right(true));
        return build();
      },
      act: (bloc) => bloc.add(const BiometricAuthRequested()),
      expect: () => [
        const BiometricAuthenticating(),
        const BiometricResult(success: true),
      ],
      verify: (_) {
        verify(
          () => service.authenticate(
            reason: BiometricBloc.authReason,
            biometricOnly: true,
          ),
        ).called(1);
      },
    );

    blocTest<BiometricBloc, BiometricState>(
      'fallo tipado (bloqueo): vuelve a Ready con lockout',
      build: () {
        when(
          () => service.queryCapability(),
        ).thenAnswer((_) async => right(capability));
        stubAuth(left(const LockedOutFailure('bloqueado', permanent: false)));
        return build();
      },
      act: (bloc) async {
        bloc.add(const BiometricStarted());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const BiometricAuthRequested());
      },
      skip: 2,
      expect: () => [
        const BiometricAuthenticating(),
        const BiometricReady(
          capability,
          lockout: LockedOutFailure('bloqueado', permanent: false),
        ),
      ],
    );

    blocTest<BiometricBloc, BiometricState>(
      'fallo tipado (no inscrito): emite BiometricFailureState',
      build: () {
        stubAuth(left(const NotEnrolledFailure('sin biometría')));
        return build();
      },
      act: (bloc) =>
          bloc.add(const BiometricAuthRequested(biometricOnly: false)),
      expect: () => [
        const BiometricAuthenticating(),
        const BiometricFailureState(NotEnrolledFailure('sin biometría')),
      ],
    );
  });
}
