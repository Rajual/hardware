# Feature: Audio: Micrófono y Reproducción (`audio`)

Grabación en sandbox temporal, vúmetro de amplitud en `dB`, cronómetro tabular y reproducción local.

- **Plataformas soportadas**: Android, iOS, Web, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: audio]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  record: ^6.2.1
  audioplayers: ^6.7.1
  path_provider: ^2.1.5
  permission_handler: 12.0.1
```

- **Plugin / API**: `record: ^6.2.1`, `audioplayers: ^6.7.1`, `path_provider: ^2.1.5`, `permission_handler: 12.0.1`
- **Permisos en runtime**: Solicita `Permission.microphone` vía `PermissionGateway` antes de iniciar la grabación.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: audio] Grabación de micrófono y monitoreo en dB. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.RECORD_AUDIO"/>
    <uses-feature android:name="android.hardware.microphone" android:required="false"/>
</manifest>
```
- **Notas Android**: Declarar `android.permission.RECORD_AUDIO` y `<uses-feature android:name="android.hardware.microphone" android:required="false"/>`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: audio] Descripción de uso de micrófono en iOS. -->
<dict>
    <key>NSMicrophoneUsageDescription</key>
    <string>Se usa el micrófono para grabar y reproducir audio en la demo de audio.</string>
</dict>
```

**`ios/Podfile`** (`permission_handler`):
```ruby
# [FEATURE: audio] Macro requerida por permission_handler en ios/Podfile
GCC_PREPROCESSOR_DEFINITIONS += [
  'PERMISSION_MICROPHONE=1',
]
```
- **Notas iOS**: Declarar `NSMicrophoneUsageDescription` en `Info.plist` y habilitar `PERMISSION_MICROPHONE=1` en `ios/Podfile`.

### Desktop / Web
- En macOS habilitar `com.apple.security.device.audio-input` en entitlements.

> **Nota clave para producción**: Almacenar las pistas en el directorio temporal (`getTemporaryDirectory()`) y ofrecer borrado inmediato evita acumular archivos de audio sensibles.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`audio_feature.dart`](audio_feature.dart) |
| Dominio (Grabación) | [`domain/audio_recorder_service.dart`](domain/audio_recorder_service.dart) |
| Servicio Flutter real | [`data/real_audio_recorder_service.dart`](data/real_audio_recorder_service.dart) |
| Estado (BLoC) | [`presentation/bloc/audio_bloc.dart`](presentation/bloc/audio_bloc.dart) |
| Vista e interactividad | [`presentation/view/audio_view.dart`](presentation/view/audio_view.dart) |
| Teoría in-app | [`theory/audio_theory.dart`](theory/audio_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/audio/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
