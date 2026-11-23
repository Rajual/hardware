# Feature: Platform Views (`platform_views`)

Incrustación de vistas nativas reales (`AndroidView` con `TextView` en Android y `UiKitView` con `UILabel` en iOS) dentro del árbol de widgets Flutter.

- **Plataformas soportadas**: Android, iOS
- **Búsqueda rápida en el repositorio**: `[FEATURE: platform_views]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  flutter:
    sdk: flutter
```

- **Plugin / API**: Nativo del motor de Flutter (`AndroidView` / `UiKitView` + `StandardMessageCodec`).
- **Permisos en runtime**: No requiere permisos.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: platform_views] Requiere NativeViewRegistrar.register(flutterEngine) en MainActivity.kt. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Copiar `platform/native/android/NativeViewRegistrar.kt` y registrar `NativeViewRegistrar.register(flutterEngine)` en `MainActivity.kt`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: platform_views] Requiere NativeViewRegistrar.register(with: registrar) en AppDelegate.swift. -->
<dict>
</dict>
```
- **Notas iOS**: Copiar `platform/native/ios/NativeViewRegistrar.swift` y registrar `NativeViewRegistrar.register(with: registrar)` en `AppDelegate.swift`.

### Desktop / Web
- Solo disponible en Android e iOS.

> **Nota clave para producción**: El identificador `viewType` (`"hardware/native_view"`) debe coincidir exactamente entre Dart, Kotlin y Swift; usa composición híbrida con moderación en listas largas por su costo de rasterización.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`platform_views_feature.dart`](platform_views_feature.dart) |
| Widget PlatformView | [`presentation/native_view.dart`](presentation/native_view.dart) |
| Estado (Cubit) | [`presentation/bloc/platform_views_cubit.dart`](presentation/bloc/platform_views_cubit.dart) |
| Vista e interactividad | [`presentation/view/platform_views_view.dart`](presentation/view/platform_views_view.dart) |
| Nativo Android (Kotlin) | [`platform/native/android/NativeViewRegistrar.kt`](platform/native/android/NativeViewRegistrar.kt) |
| Nativo iOS (Swift) | [`platform/native/ios/NativeViewRegistrar.swift`](platform/native/ios/NativeViewRegistrar.swift) |
| Teoría in-app | [`theory/platform_views_theory.dart`](theory/platform_views_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/platform_views/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/native/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
