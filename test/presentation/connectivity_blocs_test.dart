import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/features/ble/domain/ble_service.dart';
import 'package:hardware/features/ble/presentation/bloc/ble_bloc.dart';
import 'package:hardware/features/connectivity/data/real_network_service.dart';
import 'package:hardware/features/connectivity/domain/network_service.dart';
import 'package:hardware/features/connectivity/presentation/bloc/network_bloc.dart';
import 'package:hardware/features/nfc/presentation/bloc/nfc_bloc.dart';

import '../support/mocks/mock_ble_service.dart';
import '../support/mocks/mock_network_service.dart';
import '../support/mocks/mock_nfc_service.dart';

void main() {
  test('mapConnectivity: lista vacía o none => ninguna', () {
    expect(mapConnectivity(const []), {NetworkKind.none});
    expect(mapConnectivity([ConnectivityResult.none]), {NetworkKind.none});
    expect(mapConnectivity([ConnectivityResult.wifi, ConnectivityResult.vpn]), {
      NetworkKind.wifi,
      NetworkKind.vpn,
    });
  });

  test('RealNetworkService: sin SSID indica causa y conserva IP', () async {
    final s = RealNetworkService(
      check: () async => [ConnectivityResult.wifi],
      changes: () => const Stream.empty(),
      readSsid: () async => null,
      readIp: () async => '192.0.2.5',
    );
    final info = (await s.current()).toNullable()!;
    expect(info.ssid, isNull);
    expect(info.ssidCause, SsidUnavailableCause.platformRestriction);
    expect(info.ipAddress, '192.0.2.5');
  });

  test('RealNetworkService: sin conexión => ninguna sin SSID ni IP', () async {
    final s = RealNetworkService(
      check: () async => [ConnectivityResult.none],
      changes: () => const Stream.empty(),
      readSsid: () async => 'x',
      readIp: () async => 'y',
    );
    final info = (await s.current()).toNullable()!;
    expect(info.kinds, {NetworkKind.none});
    expect(info.ssid, isNull);
    expect(info.ipAddress, isNull);
  });

  test('NetworkBloc publica info y cierra la suscripción', () async {
    final bloc = NetworkBloc(service: MockNetworkService())
      ..add(const NetworkStarted());
    await bloc.stream.firstWhere((s) => s.subscriptionActive);
    expect(bloc.state.info!.kinds, {NetworkKind.wifi});
    await bloc.close();
  });

  test('BleBloc: Bluetooth apagado no escanea', () async {
    final bloc = BleBloc(service: MockBleService(state: BleAdapterState.off))
      ..add(const BleScanStarted());
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(bloc.state.scanning, isFalse);
    expect(bloc.state.adapter, BleAdapterState.off);
    await bloc.close();
  });

  test(
    'BleBloc: detener conserva la lista y cerrar libera en <500 ms',
    () async {
      final service = MockBleService(
        stepInterval: const Duration(milliseconds: 10),
      );
      final bloc = BleBloc(service: service)..add(const BleScanStarted());
      await bloc.stream.firstWhere((s) => s.devices.length >= 2);
      bloc.add(const BleScanStopped());
      await bloc.stream.firstWhere((s) => !s.scanning);
      expect(bloc.state.devices.length, greaterThanOrEqualTo(2));
      final sw = Stopwatch()..start();
      await bloc.close();
      expect(sw.elapsedMilliseconds, lessThan(500));
      expect(service.closeCalls, 1);
    },
  );

  test('BleBloc: conexión fallida muestra estado fallido', () async {
    final bloc = BleBloc(
      service: MockBleService(failConnect: true, connectDelay: Duration.zero),
    )..add(const BleDeviceSelected('AA:BB'));
    await bloc.stream.firstWhere(
      (s) => s.connection == BleConnectionStatus.failed,
    );
    expect(bloc.state.failure, isNotNull);
    await bloc.close();
  });

  test('NfcBloc: lectura muestra tecnología y registros', () async {
    final bloc = NfcBloc(service: MockNfcService(detectDelay: Duration.zero))
      ..add(const NfcReadRequested());
    await bloc.stream.firstWhere((s) => s.tag != null);
    expect(bloc.state.tag!.records, isNotEmpty);
    await bloc.close();
  });

  test('NfcBloc: etiqueta de solo lectura conserva el texto', () async {
    final bloc =
        NfcBloc(
            service: MockNfcService(detectDelay: Duration.zero, readOnly: true),
          )
          ..add(const NfcTextChanged('hola'))
          ..add(const NfcWriteRequested());
    await bloc.stream.firstWhere((s) => s.failure != null);
    expect(bloc.state.text, 'hola');
    expect(bloc.state.writeSucceeded, isFalse);
    await bloc.close();
  });

  test('NfcBloc: texto vacío o >500 se rechaza sin sesión', () async {
    final service = MockNfcService(detectDelay: Duration.zero);
    final bloc = NfcBloc(service: service)..add(const NfcWriteRequested());
    await bloc.stream.firstWhere((s) => s.failure != null);
    bloc.add(NfcTextChanged('a' * 501));
    bloc.add(const NfcWriteRequested());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.activity, NfcActivity.idle);
    await bloc.close();
  });
}
