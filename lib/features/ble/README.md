# Feature: Bluetooth Low Energy (`ble`)

Escaneo 2.4 GHz de periféricos BLE, lectura de intensidad `RSSI`, estado del adaptador y conexión GATT.

- **Plataformas soportadas**: Android, iOS, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: ble]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  flutter_blue_plus: ^2.3.15
  permission_handler: 12.0.1
```

- **Plugin / API**: `flutter_blue_plus: ^2.3.15`, `permission_handler: 12.0.1`
- **Permisos en runtime**: Solicita `Permission.bluetoothScan` y `Permission.bluetoothConnect` (Android 12+) o `Permission.bluetooth` (iOS) vía `PermissionGateway`.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: ble] Escaneo y conexión BLE (Android 12+ con neverForLocation y respaldo API <= 30). -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.BLUETOOTH_SCAN"
        android:usesPermissionFlags="neverForLocation"/>
    <uses-permission android:name="android.permission.BLUETOOTH_CONNECT"/>
    <uses-permission android:name="android.permission.BLUETOOTH" android:maxSdkVersion="30"/>
    <uses-permission android:name="android.permission.BLUETOOTH_ADMIN" android:maxSdkVersion="30"/>
    <uses-feature android:name="android.hardware.bluetooth_le" android:required="false"/>
</manifest>
```
- **Notas Android**: En Android 12+ (API 31+) usar `BLUETOOTH_SCAN` con `android:usesPermissionFlags="neverForLocation"` y `BLUETOOTH_CONNECT`; acotar `BLUETOOTH` y `BLUETOOTH_ADMIN` con `android:maxSdkVersion="30"`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: ble] Claves CoreBluetooth para iOS 13+ y versiones heredadas. -->
<dict>
    <key>NSBluetoothAlwaysUsageDescription</key>
    <string>Se usa Bluetooth para buscar y conectarse a dispositivos cercanos en la demo BLE.</string>
    <key>NSBluetoothPeripheralUsageDescription</key>
    <string>Se usa Bluetooth para buscar y conectarse a dispositivos cercanos en la demo BLE.</string>
</dict>
```

**`ios/Podfile`** (`permission_handler`):
```ruby
# [FEATURE: ble] Macro requerida por permission_handler en ios/Podfile
GCC_PREPROCESSOR_DEFINITIONS += [
  'PERMISSION_BLUETOOTH=1',
]
```
- **Notas iOS**: Declarar `NSBluetoothAlwaysUsageDescription` y `NSBluetoothPeripheralUsageDescription` en `Info.plist`, más `PERMISSION_BLUETOOTH=1` en `ios/Podfile`.

### Desktop / Web
- En macOS habilitar `com.apple.security.device.bluetooth` en entitlements.

> **Nota clave para producción**: Sin `android:usesPermissionFlags="neverForLocation"`, Android 12+ obliga a pedir además permiso de ubicación fina para recibir anuncios BLE.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`ble_feature.dart`](ble_feature.dart) |
| Dominio | [`domain/ble_service.dart`](domain/ble_service.dart) |
| Servicio Flutter real | [`data/real_ble_service.dart`](data/real_ble_service.dart) |
| Estado (BLoC) | [`presentation/bloc/ble_bloc.dart`](presentation/bloc/ble_bloc.dart) |
| Vista e interactividad | [`presentation/view/ble_view.dart`](presentation/view/ble_view.dart) |
| Teoría in-app | [`theory/ble_theory.dart`](theory/ble_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/ble/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
