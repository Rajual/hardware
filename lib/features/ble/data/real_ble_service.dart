import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';

import '../domain/ble_service.dart';

/// BLE real con `flutter_blue_plus` (Req. 8.5–8.9, 8.16, 15.3).
///
/// [license] debe reflejar el uso real de la app según la licencia de
/// `flutter_blue_plus`; por defecto se asume uso sin fines de lucro
/// (presentación educativa).
class RealBleService implements BleService {
  RealBleService({this.license = License.nonprofit});

  final License license;

  final Set<String> _connected = {};
  StreamController<Result<List<BleDevice>>>? _scanController;

  @override
  Future<Result<BleAdapterState>> adapterState() => guard(() async {
    if (!await FlutterBluePlus.isSupported) return BleAdapterState.unsupported;
    final s = await FlutterBluePlus.adapterState.first.timeout(
      const Duration(seconds: 2),
    );
    return switch (s) {
      BluetoothAdapterState.on => BleAdapterState.on,
      BluetoothAdapterState.unauthorized => BleAdapterState.unauthorized,
      BluetoothAdapterState.unavailable => BleAdapterState.unsupported,
      _ => BleAdapterState.off,
    };
  });

  @override
  Stream<Result<List<BleDevice>>> scan({required Duration timeout}) {
    unawaited(_scanController?.close());
    late final StreamController<Result<List<BleDevice>>> controller;
    StreamSubscription<List<ScanResult>>? results;
    Timer? timer;
    var finished = false;

    Future<void> finish() async {
      if (finished) return;
      finished = true;
      timer?.cancel();
      await results?.cancel();
      try {
        await FlutterBluePlus.stopScan();
      } on Object {
        // Ya detenido o plugin no disponible.
      }
      if (!controller.isClosed) await controller.close();
    }

    controller = StreamController<Result<List<BleDevice>>>(
      onListen: () async {
        try {
          results = FlutterBluePlus.onScanResults.listen(
            (list) {
              if (!controller.isClosed) {
                controller.add(right(list.map(_toDevice).toList()));
              }
            },
            onError: (Object e) {
              if (!controller.isClosed) {
                controller.add(left(mapExceptionToFailure(e)));
              }
            },
          );
          await FlutterBluePlus.startScan(timeout: timeout);
          // Respaldo del límite de escaneo en Dart (Req. 8.5).
          timer = Timer(timeout, finish);
        } on Object catch (e) {
          controller.add(left(mapExceptionToFailure(e)));
          await finish();
        }
      },
      onCancel: finish,
    );
    _scanController = controller;
    return controller.stream;
  }

  BleDevice _toDevice(ScanResult r) {
    final name = r.advertisementData.advName.isNotEmpty
        ? r.advertisementData.advName
        : r.device.platformName;
    return BleDevice(id: r.device.remoteId.str, name: name, rssi: r.rssi);
  }

  @override
  Future<Result<void>> stopScan() => guard(() async {
    final c = _scanController;
    await FlutterBluePlus.stopScan();
    if (c != null && !c.isClosed) await c.close();
  });

  @override
  Future<Result<void>> connect(
    String deviceId, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final device = BluetoothDevice.fromId(deviceId);
    try {
      await device.connect(license: license, timeout: timeout).timeout(timeout);
      _connected.add(deviceId);
      return right(null);
    } on TimeoutException {
      await _safeDisconnect(device);
      return left(const TimeoutFailure('La conexión BLE superó los 15 s'));
    } on Object catch (e) {
      await _safeDisconnect(device);
      // Mensaje sin identificadores ni descripciones del plugin.
      return left(
        e is FlutterBluePlusException
            ? const IoFailure('El dispositivo rechazó o perdió la conexión')
            : mapExceptionToFailure(e),
      );
    }
  }

  Future<void> _safeDisconnect(BluetoothDevice device) async {
    try {
      await device.disconnect(timeout: 1);
    } on Object {
      // Ignorado: el intento ya se canceló.
    }
    _connected.remove(device.remoteId.str);
  }

  @override
  Future<Result<void>> disconnect(String deviceId) => guard(() async {
    await BluetoothDevice.fromId(deviceId).disconnect(timeout: 1);
    _connected.remove(deviceId);
  });

  @override
  Future<Result<void>> requestEnable() async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) {
      return left(
        const UnsupportedFailure(
          'Esta plataforma no permite activar el Bluetooth desde la app',
        ),
      );
    }
    return guard(() => FlutterBluePlus.turnOn());
  }

  @override
  Future<void> closeSession() async {
    final ids = _connected.toList();
    _connected.clear();
    final c = _scanController;
    _scanController = null;
    try {
      await Future.wait<void>([
        if (c != null && !c.isClosed) c.close(),
        FlutterBluePlus.stopScan(),
        for (final id in ids) BluetoothDevice.fromId(id).disconnect(timeout: 1),
      ]).timeout(const Duration(milliseconds: 450));
    } on Object {
      // Cierre best-effort: nunca propaga.
    }
  }
}
