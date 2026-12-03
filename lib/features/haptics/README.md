# Feature: Retroalimentación Háptica (`haptics`)

Control del actuador LRA/ERM con patrones de impacto, secuenciador de pulsos y mini-juego "Adivina el Impulso Háptico".

- **Plataformas soportadas**: Android, iOS
- **Búsqueda rápida en el repositorio**: `[FEATURE: haptics]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  vibration: ^3.1.8
```

- **Plugin / API**: `vibration: ^3.1.8` + `HapticFeedback` de Flutter (`package:flutter/services.dart`).
- **Permisos en runtime**: No requiere permiso en runtime.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: haptics] Actuador de vibración LRA/ERM en Android. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.VIBRATE"/>
</manifest>
```
- **Notas Android**: Declarar `android.permission.VIBRATE` en `AndroidManifest.xml`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: haptics] Taptic Engine en iOS no requiere claves en Info.plist. -->
<dict>
</dict>
```
- **Notas iOS**: El Taptic Engine en iOS no requiere claves en `Info.plist`.

### Desktop / Web
- Solo disponible en Android e iOS.

> **Nota clave para producción**: Para pulsos táctiles de UI ligeros usa `HapticFeedback.lightImpact()` (cero plugins); reserva `vibration` para patrones personalizados con control de amplitud.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`haptics_feature.dart`](haptics_feature.dart) |
| Dominio | [`domain/haptics_service.dart`](domain/haptics_service.dart) |
| Servicio Flutter real | [`data/real_haptics_service.dart`](data/real_haptics_service.dart) |
| Estado (Cubit) | [`presentation/bloc/haptics_cubit.dart`](presentation/bloc/haptics_cubit.dart) |
| Vista e interactividad | [`presentation/view/haptics_view.dart`](presentation/view/haptics_view.dart) |
| Teoría in-app | [`theory/haptics_theory.dart`](theory/haptics_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/haptics/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
