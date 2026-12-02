import 'package:hardware/core/foundation/hardware_failure.dart';

class BleDevice {
  const BleDevice({required this.id, required this.name, required this.rssi});

  /// Dato sensible: enmascarar en registros.
  final String id;
  final String name;
  final int rssi;
}

enum BleAdapterState { on, off, unauthorized, unsupported }

/// Estado de la conexión con un dispositivo BLE (Req. 8.7).
enum BleConnectionStatus { connecting, connected, disconnected, failed }

abstract interface class BleService {
  Future<Result<BleAdapterState>> adapterState();
  Stream<Result<List<BleDevice>>> scan({required Duration timeout});
  Future<Result<void>> stopScan();

  /// Conecta con [deviceId]; `Right` solo si queda conectado antes de
  /// [timeout] (Req. 8.8). En caso contrario cancela el intento y devuelve
  /// un fallo con el motivo.
  Future<Result<void>> connect(
    String deviceId, {
    required Duration timeout,
  });

  /// Desconecta de [deviceId].
  Future<Result<void>> disconnect(String deviceId);

  /// Abre los ajustes del sistema o solicita activación si la plataforma lo permite.
  Future<Result<void>> requestEnable();

  /// Cierra todas las conexiones y recursos activos (Req. 8.16).
  Future<void> closeSession();
}
