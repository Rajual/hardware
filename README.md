# Hardware — Laboratorio y Referencia de Hardware Nativo en Flutter

Aplicación multiplataforma (**Android, iOS, Web, macOS, Windows, Linux**) diseñada como **catálogo vivo y repositorio de referencia para desarrolladores** sobre cómo configurar, implementar, depurar y presentar los **21 subsistemas de hardware nativo** en Flutter.

Cada hardware vive en un módulo vertical autocontenido (`lib/features/<feature_id>/`) con su código **Flutter**, sus fragmentos **Nativos (Android / iOS / Desktop)**, su documentación técnica y su lección interactiva dentro de la propia app.

---

## Navegación Rápida para Presentaciones en Vivo

1. **En el IDE (búsqueda global `Ctrl+Shift+F`)**: busca `[FEATURE: <id>]` (por ejemplo `[FEATURE: biometrics]`, `[FEATURE: ble]`, `[FEATURE: ffi]` o `[FEATURE: platform_channels]`) para saltar instantáneamente a cada línea de configuración en `pubspec.yaml`, `AndroidManifest.xml`, `Info.plist`, `ios/Podfile`, `MainActivity.kt`, `AppDelegate.swift`, `build.gradle.kts`, `proguard-rules.pro` y `CMakeLists.txt`.
2. **En la app en vivo**: abre cualquier demo y pulsa **Teoría** en la barra superior para mostrar en pantalla el fundamento técnico, el código Flutter y la ficha **Configuración Flutter y Nativa (Android / iOS)**.
3. **Guión completo de presentación**: consulta [docs/presentation-guide.md](docs/presentation-guide.md) y la [Guía de Arquitectura Feature-First](docs/feature-first-guide.md).

---

## Matriz Maestra Flutter + Nativo (21 Módulos de Hardware)

| Feature (Guía) | Plugin / Canal Flutter | Permisos Android (`AndroidManifest.xml`) | Claves iOS (`Info.plist` / `Podfile`) | Código / Config Nativa Extra |
| :--- | :--- | :--- | :--- | :--- |
| [**`accelerometer`**](lib/features/accelerometer/README.md) | `sensors_plus` | Ninguno | `NSMotionUsageDescription` | — |
| [**`gyroscope`**](lib/features/gyroscope/README.md) | `sensors_plus` | Ninguno | `NSMotionUsageDescription` | — |
| [**`magnetometer`**](lib/features/magnetometer/README.md) | `sensors_plus` | Ninguno | `NSMotionUsageDescription` | — |
| [**`barometer`**](lib/features/barometer/README.md) | `sensors_plus` | Ninguno | `NSMotionUsageDescription` | — |
| [**`light_sensor`**](lib/features/light_sensor/README.md) | `EventChannel("hardware/light")` | Ninguno | No soportado en iOS | `LightSensorRegistrar.kt` (`MainActivity.kt`) |
| [**`proximity`**](lib/features/proximity/README.md) | `EventChannel("hardware/proximity")` | Ninguno | Solo Android | `ProximitySensorRegistrar.kt` (fusión óptica `ProToS`) |
| [**`gps`**](lib/features/gps/README.md) | `geolocator`, `http`, `permission_handler` | `INTERNET`, `ACCESS_FINE/COARSE_LOCATION`, `location.gps` | `NSLocationWhenInUseUsageDescription` + `PERMISSION_LOCATION_WHENINUSE=1` | macOS `location` + `network.client` entitlements |
| [**`connectivity`**](lib/features/connectivity/README.md) | `connectivity_plus`, `network_info_plus` | `INTERNET`, `ACCESS_NETWORK/WIFI_STATE`, ubicación (SSID) | `NSLocationWhenInUseUsageDescription` + `PERMISSION_LOCATION_WHENINUSE=1` | macOS `network.client` entitlement |
| [**`ble`**](lib/features/ble/README.md) | `flutter_blue_plus`, `permission_handler` | `BLUETOOTH_SCAN` (`neverForLocation`), `BLUETOOTH_CONNECT`, legacy `maxSdkVersion="30"`, `bluetooth_le` | `NSBluetoothAlways/PeripheralUsageDescription` + `PERMISSION_BLUETOOTH=1` | macOS `device.bluetooth` entitlement |
| [**`nfc`**](lib/features/nfc/README.md) | `nfc_manager` | `NFC`, `android.hardware.nfc` | `NFCReaderUsageDescription` + capacidad CoreNFC en Xcode | — |
| [**`battery`**](lib/features/battery/README.md) | `battery_plus` | Ninguno | Ninguno | — |
| [**`camera`**](lib/features/camera/README.md) | `camera`, `image_picker`, `path_provider`, `permission_handler` | `CAMERA`, `android.hardware.camera` | `NSCameraUsageDescription` + `PERMISSION_CAMERA=1` | macOS `device.camera` entitlement |
| [**`audio`**](lib/features/audio/README.md) | `record`, `audioplayers`, `path_provider`, `permission_handler` | `RECORD_AUDIO`, `android.hardware.microphone` | `NSMicrophoneUsageDescription` + `PERMISSION_MICROPHONE=1` | macOS `device.audio-input` entitlement |
| [**`biometrics`**](lib/features/biometrics/README.md) | `local_auth` | `USE_BIOMETRIC`, `android.hardware.fingerprint` | `NSFaceIDUsageDescription` | **`MainActivity : FlutterFragmentActivity()`** (obligatorio) |
| [**`haptics`**](lib/features/haptics/README.md) | `vibration`, `HapticFeedback` | `VIBRATE` | Ninguno (Taptic Engine) | — |
| [**`storage`**](lib/features/storage/README.md) | `path_provider` | Ninguno (sandbox privado) | Ninguno (sandbox privado) | — |
| [**`multi_touch`**](lib/features/multi_touch/README.md) | Motor Flutter (`Listener`, `SchedulerBinding`) | Ninguno | `CADisableMinimumFrameDurationOnPhone` (120 Hz) | — |
| [**`input_peripherals`**](lib/features/input_peripherals/README.md) | Motor Flutter (`KeyboardListener`, `Listener`) | Ninguno | `UIApplicationSupportsIndirectInputEvents` | — |
| [**`platform_channels`**](lib/features/platform_channels/README.md) | Pigeon + `EventChannel` + `jni` / `jni_flutter` | Ninguno | Ninguno | `DeviceInfoRegistrar`, `TickerRegistrar` (Kotlin/Swift), `proguard-rules.pro` (R8), `jnigen.yaml` |
| [**`platform_views`**](lib/features/platform_views/README.md) | `AndroidView` / `UiKitView` | Ninguno | Ninguno | `NativeViewRegistrar.kt` / `NativeViewRegistrar.swift` |
| [**`ffi`**](lib/features/ffi/README.md) | `dart:ffi`, `ffi`, `ffigen`, `Isolate.run` | Ninguno | Enlace C en runner | `CMakeLists.txt` (`android`, `linux`, `windows`), `fibonacci.c/.h`, `ffigen.yaml` |

---

## Arquitectura del Proyecto (Feature-First)

- **`lib/core/`** (7 submódulos consolidados): `design_system/`, `feature/`, `infra/`, `learning/`, `permissions/`, `platform/`, `sensor_stream/`.
- **`lib/app/`**: catálogo único (`features_catalog.dart`), registro DI (`feature_registry.dart`) y enrutador (`go_router`).
- **`lib/features/<feature_id>/`**: módulos verticales aislados (`domain/`, `data/`, `presentation/`, `theory/`, `platform/`, `<id>_feature.dart`, `README.md`).

---

## Comandos de Verificación y Ejecución

```bash
# Análisis estático (0 issues)
flutter analyze

# Suite completa de pruebas (arquitectura, dominio, datos, accesibilidad y widgets)
flutter test

# Validar portabilidad e aislamiento vertical de los features
dart run tool/check_feature_portability.dart

# Validar sincronización 1:1 de AndroidManifest, Info.plist, pubspec.yaml y código nativo espejo
dart run tool/sync_platform_declarations.dart --check

# Ejecutar la aplicación
flutter run
```
