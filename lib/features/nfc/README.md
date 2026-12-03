# Feature: Near Field Communication (`nfc`)

Lectura de etiquetas NDEF a 13.56 MHz, inspección de registros y gestión de sesiones de campo RF.

- **Plataformas soportadas**: Android, iOS
- **Búsqueda rápida en el repositorio**: `[FEATURE: nfc]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  nfc_manager: ^4.1.1
```

- **Plugin / API**: `nfc_manager: ^4.1.1`
- **Permisos en runtime**: No requiere diálogo de permiso en runtime (permiso de instalación en Android; hoja del sistema CoreNFC en iOS).

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: nfc] Transceptor 13.56 MHz / etiquetas NDEF. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.NFC"/>
    <uses-feature android:name="android.hardware.nfc" android:required="false"/>
</manifest>
```
- **Notas Android**: Declarar `android.permission.NFC` y `<uses-feature android:name="android.hardware.nfc" android:required="false"/>`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: nfc] CoreNFC (requiere además Near Field Communication Tag Reading en Xcode). -->
<dict>
    <key>NFCReaderUsageDescription</key>
    <string>Se usa NFC para leer etiquetas cercanas en la demo de NFC.</string>
</dict>
```
- **Notas iOS**: Declarar `NFCReaderUsageDescription` en `Info.plist` y activar la capacidad **Near Field Communication Tag Reading** en Xcode.

### Desktop / Web
- Solo disponible en Android e iOS.

> **Nota clave para producción**: Asegúrate de detener la sesión NFC (`stopSession`) al salir de la pantalla para no bloquear otras apps o pagos sin contacto.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`nfc_feature.dart`](nfc_feature.dart) |
| Dominio | [`domain/nfc_service.dart`](domain/nfc_service.dart) |
| Servicio Flutter real | [`data/real_nfc_service.dart`](data/real_nfc_service.dart) |
| Estado (BLoC) | [`presentation/bloc/nfc_bloc.dart`](presentation/bloc/nfc_bloc.dart) |
| Vista e interactividad | [`presentation/view/nfc_view.dart`](presentation/view/nfc_view.dart) |
| Teoría in-app | [`theory/nfc_theory.dart`](theory/nfc_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/nfc/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
