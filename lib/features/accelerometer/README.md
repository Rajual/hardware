# Feature: Acelerómetro (`accelerometer`)

Lectura en tiempo real de aceleración lineal + gravedad en ejes X, Y, Z (`m/s²`), nivel de burbuja, detección de picos G y reto guiado.

- **Plataformas soportadas**: Android, iOS
- **Búsqueda rápida en el repositorio**: `[FEATURE: accelerometer]`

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
<!-- [FEATURE: accelerometer] No requiere permisos de runtime en Android. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: No requiere cambios en `MainActivity.kt` ni `build.gradle.kts`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: accelerometer] Acceso a sensores de movimiento en iOS. -->
<dict>
    <key>NSMotionUsageDescription</key>
    <string>Se usan los sensores de movimiento para mostrar acelerómetro y giroscopio en tiempo real.</string>
</dict>
```
- **Notas iOS**: Solo `NSMotionUsageDescription` en `ios/Runner/Info.plist`.

### Desktop / Web
- No disponible en Web ni Desktop (reporta `UnsupportedFailure`).

> **Nota clave para producción**: Ajusta la frecuencia (`rate`) y pausa la suscripción en segundo plano con `LifecycleCoordinator` para no drenar batería.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`accelerometer_feature.dart`](accelerometer_feature.dart) |
| Dominio | [`domain/accelerometer_service.dart`](domain/accelerometer_service.dart) |
| Servicio Flutter real | [`data/real_accelerometer_service.dart`](data/real_accelerometer_service.dart) |
| Estado (BLoC) | [`presentation/bloc/accelerometer_bloc.dart`](presentation/bloc/accelerometer_bloc.dart) |
| Vista e interactividad | [`presentation/view/accelerometer_view.dart`](presentation/view/accelerometer_view.dart) |
| Teoría in-app | [`theory/accelerometer_theory.dart`](theory/accelerometer_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/accelerometer/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
