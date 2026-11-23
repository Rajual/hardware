# Guión de Presentación para Desarrolladores

Esta guía está diseñada para **presentar en vivo** cómo usar, configurar e implementar hardware nativo en Flutter usando este repositorio y la app ejecutándose en un dispositivo físico o emulador.

---

## 1. Flujo Recomendado por Cada Hardware (3 Pasos en 2 Minutos)

Para cada sensor o capacidad que muestres durante la charla, sigue siempre este ritmo visual:

1. **Demo en vivo (App)**: abre el módulo en el teléfono/emulador, demuestra el sensor y la dinámica interactiva (nivel de burbuja, brújula, radar de proximidad, benchmark FFI/JNI, etc.).
2. **Ficha Flutter + Nativo in-app (App → Botón `Teoría`)**: pulsa **Teoría** en la barra superior para proyectar el resumen, el snippet Dart y la tarjeta **Configuración Flutter y Nativa (pubspec / Android / iOS / Archivos clave)**.
3. **Salto instantáneo en el IDE (`Ctrl+Shift+F`)**: busca `[FEATURE: <id>]` (por ejemplo `[FEATURE: biometrics]`) para mostrar en 5 segundos todas las líneas reales del repositorio:
   - `pubspec.yaml`
   - `android/app/src/main/AndroidManifest.xml`
   - `android/app/src/main/kotlin/com/example/hardware/MainActivity.kt` / `build.gradle.kts` / `proguard-rules.pro`
   - `ios/Runner/Info.plist`, `ios/Podfile`, `ios/Runner/AppDelegate.swift`
   - `lib/features/<id>/README.md` y `lib/features/<id>/data/`

---

## 2. Recorrido Sugerido por Bloques Temáticos

### Bloque A — Sensores de Plugin Estándar vs Canales Propios (10 min)
- **Plugin oficial (`sensors_plus`)**: abrir `[FEATURE: accelerometer]` y `[FEATURE: magnetometer]`. Mostrar cómo `domain/` no importa Flutter ni plugins, `data/` envuelve `sensors_plus` con `HardwareFailure`, y `LifecycleCoordinator` pausa el stream al ir a segundo plano.
- **Cuándo escribir tu propio `EventChannel`**: abrir `[FEATURE: light_sensor]` y `[FEATURE: proximity]`. Mostrar `LightSensorRegistrar.kt` (~60 líneas limpias sobre `Sensor.TYPE_LIGHT`) y `ProximitySensorRegistrar.kt` (fusión óptica para sensores virtuales Samsung `ProToS`).

### Bloque B — Permisos Modernos en Android 12+ e iOS (10 min)
- **`[FEATURE: ble]`**: mostrar en `AndroidManifest.xml` el uso de `BLUETOOTH_SCAN` con `android:usesPermissionFlags="neverForLocation"` y el respaldo `maxSdkVersion="30"`, más `ios/Podfile` (`PERMISSION_BLUETOOTH=1`).
- **`[FEATURE: gps]` y `[FEATURE: camera]`**: mostrar `PermissionGateway` + `ios/Podfile` (`GCC_PREPROCESSOR_DEFINITIONS` de `permission_handler`) + entitlements de `macos/Runner/`.

### Bloque C — Seguridad Nativa y Trampas Comunes (5 min)
- **`[FEATURE: biometrics]`**: mostrar `MainActivity.kt` heredando de **`FlutterFragmentActivity()`** (requisito obligatorio de `local_auth` en Android) y `NSFaceIDUsageDescription` en `Info.plist`. Destacar que la app jamás toca huellas ni rostros (solo confirmación booleana desde TEE/Secure Enclave).

### Bloque D — Interoperabilidad Nativa Moderna: del Canal Binario al Enlace Directo (15 min)
Escala progresiva dentro de la misma app:
1. **`[FEATURE: platform_views]`**: incrustación de vistas nativas (`AndroidView` / `UiKitView`) vía `NativeViewRegistrar.kt` / `.swift`.
2. **`[FEATURE: platform_channels]` (Pigeon + EventChannel)**: contrato fuertemente tipado (`lib/features/platform_channels/platform/native/device_info.dart`) sin strings frágiles ni `Map<dynamic, dynamic>`.
3. **`[FEATURE: ffi]` (`dart:ffi` + `ffigen` + `Isolate.run`)**: biblioteca C real (`fibonacci.c/.h`, `CMakeLists.txt` compartido por Android/Linux/Windows, `ffigen.yaml`) y toggle en vivo **Hilo principal vs `Isolate.run`** para evitar jank.
4. **`[FEATURE: platform_channels]` (Direct JNI con `package:jni` / `jnigen`)**: benchmark en vivo en microsegundos (**Pigeon asíncrono vs Direct JNI síncrono** sobre `android.os.Build`), liberación determinista de referencias globales con `jni.using((arena) => ...)` y reglas `-keep` en `android/app/proguard-rules.pro` para builds `--release`.

---

## 3. Tabla de "Trampas Reales en Producción" (Gotchas)

| Hardware | Trampa frecuente | Dónde mostrar la solución en este repo |
| :--- | :--- | :--- |
| **`biometrics`** | Crash en Android con `FlutterActivity` en vez de `FlutterFragmentActivity` | `android/app/src/main/kotlin/com/example/hardware/MainActivity.kt` |
| **`ble`** | Android 12+ exige ubicación si omites `neverForLocation` | `android/app/src/main/AndroidManifest.xml` (`[FEATURE: ble]`) |
| **`camera`/`audio`/`gps`/`ble`** | `permission_handler` siempre devuelve `denied` en iOS | `ios/Podfile` (`GCC_PREPROCESSOR_DEFINITIONS`) |
| **`proximity`** | Sensores virtuales (`ProToS`) no reaccionan sobre una mesa | `ProximitySensorRegistrar.kt` (fusión `TYPE_PROXIMITY` + `TYPE_LIGHT`) |
| **`ffi`** | Llamadas FFI pesadas congelan fotogramas (jank) y `DynamicLibrary` no es serializable entre Isolates | `lib/features/ffi/data/real_fibonacci_service.dart` (`Isolate.run` con función top-level que abre `libfibonacci` en el worker) |
| **`platform_channels` (JNI)** | Fuga de memoria en tabla JNI o crash en `--release` por R8 | `android_build_jni_bindings.g.dart` (`jni.using`) y `android/app/proguard-rules.pro` |

---

## 4. Checklist Pre-Presentación

```bash
# Confirmar que todo compila, pasa tests y la documentación está 100% sincronizada:
flutter analyze
dart run tool/check_feature_portability.dart
dart run tool/sync_platform_declarations.dart --check
flutter test
```
