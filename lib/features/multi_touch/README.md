# Feature: Multi-Touch y Refresco VSYNC (`multi_touch`)

Seguimiento simultáneo de múltiples punteros capacitivos (`Listener`) y medición en tiempo real de la tasa de refresco VSYNC (`Hz`).

- **Plataformas soportadas**: Android, iOS, Web, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: multi_touch]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  flutter:
    sdk: flutter
```

- **Plugin / API**: Nativo del motor de Flutter (`Listener`, `SchedulerBinding`). Cero plugins externos.
- **Permisos en runtime**: No requiere permisos.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: multi_touch] Eventos táctiles provistos directamente por el motor de Flutter. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Sin configuración nativa adicional.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: multi_touch] No requiere claves en Info.plist. -->
<dict>
</dict>
```
- **Notas iOS**: `CADisableMinimumFrameDurationOnPhone=true` en `Info.plist` habilita 120 Hz en dispositivos ProMotion.

### Desktop / Web
- Funciona en todas las plataformas.

> **Nota clave para producción**: Usar `Listener` en lugar de `GestureDetector` entrega eventos crudos `PointerDown/Move/Up` sin competir en la arena de gestos.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`multi_touch_feature.dart`](multi_touch_feature.dart) |
| Dominio | [`domain/pointer_rules.dart`](domain/pointer_rules.dart) |
| Estado táctil (Cubit) | [`presentation/bloc/multitouch_cubit.dart`](presentation/bloc/multitouch_cubit.dart) |
| Estado VSYNC (Cubit) | [`presentation/bloc/refresh_rate_cubit.dart`](presentation/bloc/refresh_rate_cubit.dart) |
| Vista e interactividad | [`presentation/view/multitouch_view.dart`](presentation/view/multitouch_view.dart) |
| Teoría in-app | [`theory/multi_touch_theory.dart`](theory/multi_touch_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/multi_touch/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
