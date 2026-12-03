# Feature: Cámara CMOS (`camera`)

Vista previa en vivo con retícula de tercios, captura de fotos/video, cambio de lente, flash y zoom lineal.

- **Plataformas soportadas**: Android, iOS, Web, macOS
- **Búsqueda rápida en el repositorio**: `[FEATURE: camera]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  camera: ^0.12.0+1
  image_picker: ^1.2.2
  path_provider: ^2.1.5
  permission_handler: 12.0.1
```

- **Plugin / API**: `camera: ^0.12.0+1`, `image_picker: ^1.2.2`, `path_provider: ^2.1.5`, `permission_handler: 12.0.1`
- **Permisos en runtime**: Solicita `Permission.camera` vía `PermissionGateway` antes de inicializar el controlador.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: camera] Acceso a cámara CMOS (foto y video). -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-feature android:name="android.hardware.camera" android:required="false"/>
</manifest>
```
- **Notas Android**: Declarar `android.permission.CAMERA` y `<uses-feature android:name="android.hardware.camera" android:required="false"/>`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: camera] Descripción de uso de cámara en iOS. -->
<dict>
    <key>NSCameraUsageDescription</key>
    <string>Se usa la cámara para mostrar la vista previa y capturar fotos o video en la demo de cámara.</string>
</dict>
```

**`ios/Podfile`** (`permission_handler`):
```ruby
# [FEATURE: camera] Macro requerida por permission_handler en ios/Podfile
GCC_PREPROCESSOR_DEFINITIONS += [
  'PERMISSION_CAMERA=1',
]
```
- **Notas iOS**: Declarar `NSCameraUsageDescription` en `Info.plist` y habilitar `PERMISSION_CAMERA=1` en `ios/Podfile`.

### Desktop / Web
- En macOS habilitar `com.apple.security.device.camera` en entitlements.

> **Nota clave para producción**: Libera siempre `CameraController.dispose()` al pasar a `paused` o salir de la vista; dejar la cámara abierta bloquea el hardware para todo el sistema.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`camera_feature.dart`](camera_feature.dart) |
| Dominio | [`domain/camera_service.dart`](domain/camera_service.dart) |
| Servicio Flutter real | [`data/real_camera_service.dart`](data/real_camera_service.dart) |
| Estado (BLoC) | [`presentation/bloc/camera_bloc.dart`](presentation/bloc/camera_bloc.dart) |
| Vista e interactividad | [`presentation/view/camera_view.dart`](presentation/view/camera_view.dart) |
| Teoría in-app | [`theory/camera_theory.dart`](theory/camera_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/camera/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
