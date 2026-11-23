# Feature: Sensor de Proximidad y Fusión Óptica (`proximity`)

Detección de cercanía mediante `EventChannel("hardware/proximity")` con fusión en tiempo real de `TYPE_PROXIMITY`, oclusión óptica (`TYPE_LIGHT`) e inclinación (`TYPE_ACCELEROMETER`).

- **Plataformas soportadas**: Android
- **Búsqueda rápida en el repositorio**: `[FEATURE: proximity]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  flutter:
    sdk: flutter
```

- **Plugin / API**: Canal nativo propio `EventChannel("hardware/proximity")` (sin plugin de terceros).
- **Permisos en runtime**: No requiere permiso en runtime.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: proximity] No requiere permisos en AndroidManifest.xml.
     Requiere registrar ProximitySensorRegistrar.register(flutterEngine, applicationContext)
     en MainActivity.kt (ver platform/native/android/ProximitySensorRegistrar.kt). -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Copiar `platform/native/android/ProximitySensorRegistrar.kt` y registrar `ProximitySensorRegistrar.register(flutterEngine, applicationContext)` en `MainActivity.kt`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: proximity] Solo activo en Android mediante EventChannel nativo. -->
<dict>
</dict>
```
- **Notas iOS**: En iOS `UIDevice.isProximityMonitoringEnabled` apaga la pantalla automáticamente; esta demo usa Android nativo.

### Desktop / Web
- Solo disponible en Android.

> **Nota clave para producción**: En dispositivos modernos con sensores virtuales como Samsung ProToS (`Ear Hover`), el driver solo dispara al detectar gesto de llamada; la fusión con `TYPE_LIGHT` resuelve la detección continua sobre mesa.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`proximity_feature.dart`](proximity_feature.dart) |
| Dominio | [`domain/proximity_service.dart`](domain/proximity_service.dart) |
| Servicio Flutter real | [`data/real_proximity_service.dart`](data/real_proximity_service.dart) |
| Estado (BLoC) | [`presentation/bloc/proximity_bloc.dart`](presentation/bloc/proximity_bloc.dart) |
| Vista e interactividad | [`presentation/view/proximity_view.dart`](presentation/view/proximity_view.dart) |
| Nativo Android (Kotlin) | [`platform/native/android/ProximitySensorRegistrar.kt`](platform/native/android/ProximitySensorRegistrar.kt) |
| Teoría in-app | [`theory/proximity_theory.dart`](theory/proximity_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/proximity/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/native/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
