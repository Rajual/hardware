# Feature: Sensor de Luz Ambiental (`light_sensor`)

Medición de iluminancia ambiental en lux (`lx`) mediante `EventChannel` nativo Android (`Sensor.TYPE_LIGHT`), fotómetro óptico y detector de oclusión.

- **Plataformas soportadas**: Android
- **Búsqueda rápida en el repositorio**: `[FEATURE: light_sensor]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  flutter:
    sdk: flutter
```

- **Plugin / API**: Canal nativo propio `EventChannel("hardware/light")` (sin plugin de terceros).
- **Permisos en runtime**: No requiere permiso en runtime.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: light_sensor] No requiere permisos en AndroidManifest.xml.
     Requiere registrar LightSensorRegistrar.register(flutterEngine, applicationContext)
     en MainActivity.kt (ver platform/native/android/LightSensorRegistrar.kt). -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Copiar `platform/native/android/LightSensorRegistrar.kt` y registrar `LightSensorRegistrar.register(flutterEngine, applicationContext)` en `MainActivity.kt`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: light_sensor] iOS no expone API pública de luxómetro. -->
<dict>
</dict>
```
- **Notas iOS**: iOS no expone API pública para el sensor de luz ambiental (ALS).

### Desktop / Web
- No disponible en iOS, Web ni Desktop.

> **Nota clave para producción**: Es un ejemplo ideal para enseñar cuándo un `EventChannel` de ~60 líneas en Kotlin es más limpio y confiable que un plugin comunitario sin mantenimiento.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`light_sensor_feature.dart`](light_sensor_feature.dart) |
| Dominio | [`domain/light_sensor_service.dart`](domain/light_sensor_service.dart) |
| Servicio Flutter real | [`data/real_light_sensor_service.dart`](data/real_light_sensor_service.dart) |
| Estado (BLoC) | [`presentation/bloc/light_bloc.dart`](presentation/bloc/light_bloc.dart) |
| Vista e interactividad | [`presentation/view/light_view.dart`](presentation/view/light_view.dart) |
| Nativo Android (Kotlin) | [`platform/native/android/LightSensorRegistrar.kt`](platform/native/android/LightSensorRegistrar.kt) |
| Teoría in-app | [`theory/light_theory.dart`](theory/light_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/light_sensor/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/native/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
