# Feature: Biometría y Enclave Seguro (`biometrics`)

Consulta de capacidades biométricas y autenticación en TEE/Keystore (huella, Face ID, iris) devolviendo solo confirmación booleana o fallo tipado.

- **Plataformas soportadas**: Android, iOS, macOS, Windows
- **Búsqueda rápida en el repositorio**: `[FEATURE: biometrics]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  local_auth: ^3.0.1
```

- **Plugin / API**: `local_auth: ^3.0.1`
- **Permisos en runtime**: No requiere diálogo de `permission_handler`; el sistema muestra el prompt biométrico nativo.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: biometrics] Autenticación con BiometricPrompt.
     IMPORTANTE: MainActivity.kt DEBE extender FlutterFragmentActivity() en lugar de FlutterActivity(). -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.USE_BIOMETRIC"/>
    <uses-feature android:name="android.hardware.fingerprint" android:required="false"/>
</manifest>
```
- **Notas Android**: **CRÍTICO**: `android/app/src/main/kotlin/.../MainActivity.kt` **DEBE extender `FlutterFragmentActivity()`** en lugar de `FlutterActivity()`. Además declarar `USE_BIOMETRIC` y `<uses-feature android.hardware.fingerprint android:required="false"/>`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: biometrics] Descripción obligatoria para Face ID en iOS. -->
<dict>
    <key>NSFaceIDUsageDescription</key>
    <string>Se usa Face ID para demostrar la autenticación biométrica del dispositivo.</string>
</dict>
```
- **Notas iOS**: Declarar `NSFaceIDUsageDescription` en `ios/Runner/Info.plist`.

### Desktop / Web
- Compatible con Touch ID en macOS y Windows Hello en Windows.

> **Nota clave para producción**: El error más común al integrar `local_auth` en Android es dejar `class MainActivity : FlutterActivity()`, lo que provoca una excepción en tiempo de ejecución al lanzar `BiometricPrompt`.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`biometrics_feature.dart`](biometrics_feature.dart) |
| Dominio | [`domain/biometric_service.dart`](domain/biometric_service.dart) |
| Servicio Flutter real | [`data/real_biometric_service.dart`](data/real_biometric_service.dart) |
| Mapeo de errores | [`data/biometric_error_mapper.dart`](data/biometric_error_mapper.dart) |
| Estado (BLoC) | [`presentation/bloc/biometric_bloc.dart`](presentation/bloc/biometric_bloc.dart) |
| Vista e interactividad | [`presentation/view/biometric_view.dart`](presentation/view/biometric_view.dart) |
| Teoría in-app | [`theory/biometric_theory.dart`](theory/biometric_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/biometrics/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
