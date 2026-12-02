import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/ble/domain/ble_service.dart';

/// Doble de prueba para la demo BLE (no se usa en producción).
class MockBleService implements BleService {
  MockBleService({
    this.state = BleAdapterState.on,
    this.stepInterval = const Duration(milliseconds: 500),
    this.connectDelay = const Duration(seconds: 1),
    this.failConnect = false,
    this.devices = const [
      BleDevice(id: 'AA:BB:CC:00:00:01', name: 'Sensor simulado', rssi: -52),
      BleDevice(id: 'AA:BB:CC:00:00:02', name: '', rssi: -71),
      BleDevice(id: 'AA:BB:CC:00:00:03', name: 'Pulsera simulada', rssi: -88),
    ],
  });

  BleAdapterState state;
  final Duration stepInterval;
  final Duration connectDelay;
  final bool failConnect;
  final List<BleDevice> devices;

  StreamController<Result<List<BleDevice>>>? _controller;
  Timer? _timer;
  int stopCalls = 0;
  int closeCalls = 0;

  @override
  Future<Result<BleAdapterState>> adapterState() async => right(state);

  @override
  Stream<Result<List<BleDevice>>> scan({required Duration timeout}) {
    _end();
    late final StreamController<Result<List<BleDevice>>> c;
    var count = 0;
    Timer? limit;
    c = StreamController<Result<List<BleDevice>>>(
      onListen: () {
        _timer = Timer.periodic(stepInterval, (_) {
          if (count < devices.length && !c.isClosed) {
            count++;
            c.add(right(devices.take(count).toList()));
          }
        });
        limit = Timer(timeout, () {
          if (!c.isClosed) unawaited(c.close());
          _timer?.cancel();
        });
      },
      onCancel: () {
        limit?.cancel();
        _timer?.cancel();
      },
    );
    _controller = c;
    return c.stream;
  }

  void _end() {
    _timer?.cancel();
    final c = _controller;
    _controller = null;
    if (c != null && !c.isClosed) unawaited(c.close());
  }

  @override
  Future<Result<void>> stopScan() async {
    stopCalls++;
    _end();
    return right(null);
  }

  @override
  Future<Result<void>> connect(
    String deviceId, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    await Future<void>.delayed(connectDelay);
    if (failConnect) {
      return left(const IoFailure('Conexión simulada rechazada'));
    }
    return right(null);
  }

  @override
  Future<Result<void>> disconnect(String deviceId) async => right(null);

  @override
  Future<Result<void>> requestEnable() async {
    state = BleAdapterState.on;
    return right(null);
  }

  @override
  Future<void> closeSession() async {
    closeCalls++;
    _end();
  }
}
