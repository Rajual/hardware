# Feature: Giroscopio (`gyroscope`)

Velocidad de rotación angular (`rad/s`) en X, Y, Z con horizonte angular vectorial y reto de control angular.

- **Plataformas soportadas**: Android, iOS
- **Búsqueda rápida en el repositorio**: `[FEATURE: gyroscope]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  sensors_plus: ^7.1.1
```

- **Plugin / API**: `sensors_plus: ^7.1.1`
- **Permisos en runtime**: No requiere permiso en runtime.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: gyroscope] No requiere permisos de runtime en Android. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: No requiere cambios en `MainActivity.kt` ni `build.gradle.kts`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: gyroscope] Acceso a sensores de movimiento en iOS. -->
<dict>
    <key>NSMotionUsageDescription</key>
    <string>Se usan los sensores de movimiento para mostrar acelerómetro y giroscopio en tiempo real.</string>
</dict>
```
- **Notas iOS**: Solo `NSMotionUsageDescription` en `ios/Runner/Info.plist`.

### Desktop / Web
- No disponible en Web ni Desktop.

> **Nota clave para producción**: En dispositivos económicos sin giroscopio físico (MEMS), `HardwareProbeRegistrar` lo detecta sin pedir permisos y la app degrada con `UnsupportedFailure`.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`gyroscope_feature.dart`](gyroscope_feature.dart) |
| Dominio | [`domain/gyroscope_service.dart`](domain/gyroscope_service.dart) |
| Servicio Flutter real | [`data/real_gyroscope_service.dart`](data/real_gyroscope_service.dart) |
| Estado (BLoC) | [`presentation/bloc/gyroscope_bloc.dart`](presentation/bloc/gyroscope_bloc.dart) |
| Vista e interactividad | [`presentation/view/gyroscope_view.dart`](presentation/view/gyroscope_view.dart) |
| Teoría in-app | [`theory/gyroscope_theory.dart`](theory/gyroscope_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/gyroscope/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
