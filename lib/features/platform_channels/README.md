# Feature: Platform Channels, Pigeon y Direct JNI (`platform_channels`)

Puente tipado con **Pigeon** (`MethodChannel`), stream nativo (`EventChannel`), y **benchmark en vivo Pigeon vs Direct JNI (`package:jni` / `jnigen` + `Arena`)** sobre `android.os.Build`.

- **Plataformas soportadas**: Android, iOS
- **Búsqueda rápida en el repositorio**: `[FEATURE: platform_channels]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  jni: ^1.2.1
  jni_flutter: ^1.1.0
  pigeon: any
```

- **Plugin / API**: `jni: ^1.2.1`, `jni_flutter: ^1.1.0`, `pigeon: any` (codegen)
- **Permisos en runtime**: No requiere permisos en runtime.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: platform_channels] No requiere permisos en AndroidManifest.xml.
     Requiere DeviceInfoRegistrar, TickerRegistrar en MainActivity.kt y reglas R8 en proguard-rules.pro. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Registrar `DeviceInfoRegistrar` y `TickerRegistrar` en `MainActivity.kt`, enlazar `proguard-rules.pro` en `android/app/build.gradle.kts` para evitar que R8 elimine clases invocadas vía JNI (`jnigen.yaml` en raíz).

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: platform_channels] Requiere DeviceInfoRegistrar y TickerRegistrar en AppDelegate.swift. -->
<dict>
</dict>
```
- **Notas iOS**: Registrar `DeviceInfoRegistrar` y `TickerRegistrar` en `ios/Runner/AppDelegate.swift`.

### Desktop / Web
- Demo enfocada en canales móviles Android/iOS; Direct JNI requiere runtime ART de Android.

> **Nota clave para producción**: Siempre libera referencias globales JNI con `jni.using((arena) => ...)` o `.release()`, y protege las clases Java con reglas `-keep` en `proguard-rules.pro` para builds `--release`.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`platform_channels_feature.dart`](platform_channels_feature.dart) |
| Canal Pigeon (Flutter) | [`data/device_info_channel.dart`](data/device_info_channel.dart) |
| Bindings Direct JNI | [`data/android_build_jni_bindings.g.dart`](data/android_build_jni_bindings.g.dart) |
| Lector cronometrado JNI | [`data/jni_device_info_reader.dart`](data/jni_device_info_reader.dart) |
| Esquema Pigeon | [`platform/native/device_info.dart`](platform/native/device_info.dart) |
| Nativo Android (Kotlin) | [`platform/native/android/DeviceInfoRegistrar.kt`](platform/native/android/DeviceInfoRegistrar.kt) |
| Nativo iOS (Swift) | [`platform/native/ios/DeviceInfoRegistrar.swift`](platform/native/ios/DeviceInfoRegistrar.swift) |
| Reglas R8/ProGuard | [`platform/native/android/proguard-rules.pro`](platform/native/android/proguard-rules.pro) |
| Estado (Cubit) | [`presentation/bloc/platform_channels_cubit.dart`](presentation/bloc/platform_channels_cubit.dart) |
| Vista e interactividad | [`presentation/view/platform_channels_view.dart`](presentation/view/platform_channels_view.dart) |
| Teoría in-app | [`theory/platform_channels_theory.dart`](theory/platform_channels_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/platform_channels/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/native/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
