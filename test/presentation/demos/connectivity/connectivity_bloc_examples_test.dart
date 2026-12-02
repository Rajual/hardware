import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/ble/domain/ble_service.dart';
import 'package:hardware/features/ble/presentation/bloc/ble_bloc.dart';
import 'package:hardware/features/connectivity/domain/network_service.dart';
import 'package:hardware/features/connectivity/presentation/bloc/network_bloc.dart';
import 'package:hardware/features/nfc/domain/nfc_service.dart';
import 'package:hardware/features/nfc/presentation/bloc/nfc_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockNetwork extends Mock implements NetworkService {}

class _MockBle extends Mock implements BleService {}

class _MockNfc extends Mock implements NfcService {}

Result<void> _ok() => const Right(null);

void main() {
  setUpAll(() => registerFallbackValue(Duration.zero));

  group('NetworkBloc', () {
    late _MockNetwork service;
    setUp(() {
      service = _MockNetwork();
      when(() => service.watch()).thenAnswer((_) => const Stream.empty());
    });

    blocTest<NetworkBloc, NetworkState>(
      'éxito: publica la información y activa la suscripción',
      build: () {
        when(() => service.current()).thenAnswer(
          (_) async => const Right(
            NetworkInfo(kinds: {NetworkKind.wifi}, ipAddress: '192.0.2.5'),
          ),
        );
        return NetworkBloc(service: service);
      },
      act: (b) => b.add(const NetworkStarted()),
      expect: () => [
        const NetworkState(),
        isA<NetworkState>()
            .having((s) => s.info?.kinds, 'kinds', {NetworkKind.wifi})
            .having((s) => s.loading, 'loading', isFalse),
        isA<NetworkState>().having(
          (s) => s.subscriptionActive,
          'subscriptionActive',
          isTrue,
        ),
      ],
    );

    blocTest<NetworkBloc, NetworkState>(
      'fallo tipado: conserva el fallo y deja de cargar',
      build: () {
        when(() => service.current()).thenAnswer(
          (_) async => const Left(UnknownFailure('Sin acceso a la red')),
        );
        return NetworkBloc(service: service);
      },
      act: (b) => b.add(const NetworkStarted()),
      expect: () => [
        const NetworkState(),
        isA<NetworkState>()
            .having((s) => s.failure, 'failure', isA<UnknownFailure>())
            .having((s) => s.loading, 'loading', isFalse)
            .having((s) => s.subscriptionActive, 'subscriptionActive', isFalse),
        isA<NetworkState>(),
      ],
    );
  });

  group('BleBloc', () {
    late _MockBle service;
    const device = BleDevice(id: 'AA:BB', name: 'Sensor', rssi: -60);

    setUp(() {
      service = _MockBle();
      when(() => service.closeSession()).thenAnswer((_) async {});
      when(() => service.stopScan()).thenAnswer((_) async => _ok());
    });

    blocTest<BleBloc, BleState>(
      'escaneo con éxito usa 10 s y lista el dispositivo',
      build: () {
        when(() => service.adapterState())
            .thenAnswer((_) async => const Right(BleAdapterState.on));
        when(() => service.scan(timeout: any(named: 'timeout'))).thenAnswer(
          (_) => Stream.value(const Right([device])),
        );
        return BleBloc(service: service);
      },
      act: (b) => b.add(const BleScanStarted()),
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        verify(() => service.scan(timeout: kBleScanTimeout)).called(1);
        expect(kBleScanTimeout, const Duration(seconds: 10));
        expect(b.state.devices.single.id, 'AA:BB');
        expect(b.state.scanning, isFalse);
      },
    );

    blocTest<BleBloc, BleState>(
      'fallo tipado en el escaneo: permiso denegado',
      build: () {
        when(() => service.adapterState())
            .thenAnswer((_) async => const Right(BleAdapterState.on));
        when(() => service.scan(timeout: any(named: 'timeout'))).thenAnswer(
          (_) => Stream.value(const Left(PermissionFailure('Sin permiso'))),
        );
        return BleBloc(service: service);
      },
      act: (b) => b.add(const BleScanStarted()),
      wait: const Duration(milliseconds: 50),
      verify: (b) {
        expect(b.state.failure, isA<PermissionFailure>());
        expect(b.state.scanning, isFalse);
      },
    );

    blocTest<BleBloc, BleState>(
      'Bluetooth apagado: no inicia el escaneo',
      build: () {
        when(() => service.adapterState())
            .thenAnswer((_) async => const Right(BleAdapterState.off));
        return BleBloc(service: service);
      },
      act: (b) => b.add(const BleScanStarted()),
      expect: () => [const BleState(adapter: BleAdapterState.off)],
      verify: (_) =>
          verifyNever(() => service.scan(timeout: any(named: 'timeout'))),
    );

    blocTest<BleBloc, BleState>(
      'conexión con éxito usa el límite de 15 s (Req. 8.8)',
      build: () {
        when(() => service.connect(any(), timeout: any(named: 'timeout')))
            .thenAnswer((_) async => _ok());
        return BleBloc(service: service);
      },
      act: (b) => b.add(const BleDeviceSelected('AA:BB')),
      expect: () => [
        const BleState(
          selectedId: 'AA:BB',
          connection: BleConnectionStatus.connecting,
        ),
        const BleState(
          selectedId: 'AA:BB',
          connection: BleConnectionStatus.connected,
        ),
      ],
      verify: (_) {
        verify(() => service.connect('AA:BB', timeout: kBleConnectTimeout))
            .called(1);
        expect(kBleConnectTimeout, const Duration(seconds: 15));
      },
    );

    blocTest<BleBloc, BleState>(
      'fallo tipado: tiempo agotado al conectar => estado failed',
      build: () {
        when(() => service.connect(any(), timeout: any(named: 'timeout')))
            .thenAnswer(
          (_) async => const Left(TimeoutFailure('Conexión agotada')),
        );
        return BleBloc(service: service);
      },
      act: (b) => b.add(const BleDeviceSelected('AA:BB')),
      expect: () => [
        const BleState(
          selectedId: 'AA:BB',
          connection: BleConnectionStatus.connecting,
        ),
        const BleState(
          selectedId: 'AA:BB',
          connection: BleConnectionStatus.failed,
          failure: TimeoutFailure('Conexión agotada'),
        ),
      ],
    );

    test('cerrar libera la sesión', () async {
      final bloc = BleBloc(service: service);
      await bloc.close();
      verify(() => service.closeSession()).called(1);
    });
  });

  group('NfcBloc', () {
    late _MockNfc service;
    const tag = NfcTagData(technology: 'Ndef', records: ['hola']);

    setUp(() {
      service = _MockNfc();
      when(() => service.closeSession()).thenAnswer((_) async {});
    });

    blocTest<NfcBloc, NfcState>(
      'inicio: consulta disponibilidad y si está desactivado',
      build: () {
        when(() => service.isAvailable())
            .thenAnswer((_) async => const Right(true));
        when(() => service.isDisabled())
            .thenAnswer((_) async => const Right(true));
        return NfcBloc(service: service);
      },
      act: (b) => b.add(const NfcStarted()),
      expect: () => [const NfcState(available: true, disabled: true)],
    );

    blocTest<NfcBloc, NfcState>(
      'lectura con éxito usa el límite de 30 s (Req. 8.13)',
      build: () {
        when(() => service.readTag(timeout: any(named: 'timeout')))
            .thenAnswer((_) async => const Right(tag));
        return NfcBloc(service: service);
      },
      act: (b) => b.add(const NfcReadRequested()),
      expect: () => [
        const NfcState(activity: NfcActivity.reading),
        const NfcState(tag: tag),
      ],
      verify: (_) {
        verify(() => service.readTag(timeout: kNfcSessionTimeout)).called(1);
        expect(kNfcSessionTimeout, const Duration(seconds: 30));
      },
    );

    blocTest<NfcBloc, NfcState>(
      'fallo tipado: tiempo agotado en lectura',
      build: () {
        when(() => service.readTag(timeout: any(named: 'timeout')))
            .thenAnswer(
          (_) async => const Left(TimeoutFailure('Sin etiqueta')),
        );
        return NfcBloc(service: service);
      },
      act: (b) => b.add(const NfcReadRequested()),
      expect: () => [
        const NfcState(activity: NfcActivity.reading),
        const NfcState(failure: TimeoutFailure('Sin etiqueta')),
      ],
    );

    blocTest<NfcBloc, NfcState>(
      'escritura con éxito conserva el texto',
      build: () {
        when(() => service.writeText(any(), timeout: any(named: 'timeout')))
            .thenAnswer((_) async => _ok());
        return NfcBloc(service: service);
      },
      seed: () => const NfcState(text: 'hola'),
      act: (b) => b.add(const NfcWriteRequested()),
      expect: () => [
        const NfcState(text: 'hola', activity: NfcActivity.writing),
        const NfcState(text: 'hola', writeSucceeded: true),
      ],
    );

    blocTest<NfcBloc, NfcState>(
      'fallo tipado al escribir conserva el texto del usuario',
      build: () {
        when(() => service.writeText(any(), timeout: any(named: 'timeout')))
            .thenAnswer((_) async => const Left(IoFailure('Solo lectura')));
        return NfcBloc(service: service);
      },
      seed: () => const NfcState(text: 'hola'),
      act: (b) => b.add(const NfcWriteRequested()),
      expect: () => [
        const NfcState(text: 'hola', activity: NfcActivity.writing),
        const NfcState(text: 'hola', failure: IoFailure('Solo lectura')),
      ],
    );

    blocTest<NfcBloc, NfcState>(
      'texto vacío o de más de 500 caracteres no abre sesión',
      build: () => NfcBloc(service: service),
      act: (b) async {
        b.add(const NfcWriteRequested());
        await Future<void>.delayed(Duration.zero);
        b
          ..add(NfcTextChanged('a' * 501))
          ..add(const NfcWriteRequested());
      },
      verify: (b) {
        verifyNever(
          () => service.writeText(any(), timeout: any(named: 'timeout')),
        );
        expect(b.state.failure, isA<UnknownFailure>());
        expect(b.state.activity, NfcActivity.idle);
      },
    );

    test('cerrar libera la sesión NFC', () async {
      final bloc = NfcBloc(service: service);
      await bloc.close();
      verify(() => service.closeSession()).called(1);
    });
  });
}
