# Feature: Bluetooth Low Energy (BLE)

Módulo autónomo para escaneo de periféricos BLE, lectura de RSSI, estado del adaptador y establecimiento de conexiones con dispositivos Bluetooth.

## Contenido

- `domain/`: Interfaces `BleService`, entidades `BleDevice`, `BleAdapterState`, `BleConnectionStatus`.
- `data/`: `RealBleService` sobre `flutter_blue_plus`.
- `presentation/`: `BleBloc`, `BleView` y cadenas en español.
- `theory/`: Conceptos teóricos de perfiles GATT, publicidad BLE y ciclo de vida de conexión.
- `platform/`: Fragmentos para Android (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, `BLUETOOTH`, `BLUETOOTH_ADMIN`) e iOS (`NSBluetoothAlwaysUsageDescription`).
