import '../failures/hardware_failure.dart';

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
    Duration timeout = const Duration(seconds: 15),
  });

  Future<Result<void>> disconnect(String deviceId);

  /// Intenta activar el Bluetooth (solo Android). En otras plataformas
  /// devuelve [UnsupportedFailure] y la UI ofrece abrir los ajustes (Req. 8.9).
  Future<Result<void>> requestEnable();

  /// Detiene el escaneo y desconecta todo; debe terminar en < 500 ms
  /// (Req. 8.16). No lanza.
  Future<void> closeSession();
}
