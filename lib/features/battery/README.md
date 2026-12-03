# Feature: Batería y Energía (`battery`)

Telemetría Li-Ion (nivel %, estado de carga, modo ahorro) y simulador interactivo de impacto energético por tasa de muestreo.

- **Plataformas soportadas**: Android, iOS, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: battery]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  battery_plus: ^7.1.2
```

- **Plugin / API**: `battery_plus: ^7.1.2`
- **Permisos en runtime**: No requiere permisos en runtime ni en manifiestos.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: battery] No requiere permisos especiales en AndroidManifest.xml. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Sin configuración adicional en Android.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: battery] No requiere claves de privacidad en Info.plist. -->
<dict>
</dict>
```
- **Notas iOS**: Sin configuración adicional en iOS (nota: en simulador iOS devuelve nivel desconocido).

### Desktop / Web
- Soportado en macOS, Windows y Linux.

> **Nota clave para producción**: En Android 10+ el ahorro de batería (`isInBatterySaveMode`) estrangula tareas en segundo plano y sensores de alta frecuencia.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`battery_feature.dart`](battery_feature.dart) |
| Dominio | [`domain/battery_service.dart`](domain/battery_service.dart) |
| Servicio Flutter real | [`data/real_battery_service.dart`](data/real_battery_service.dart) |
| Estado (BLoC) | [`presentation/bloc/battery_bloc.dart`](presentation/bloc/battery_bloc.dart) |
| Vista e interactividad | [`presentation/view/battery_view.dart`](presentation/view/battery_view.dart) |
| Teoría in-app | [`theory/battery_theory.dart`](theory/battery_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/battery/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
