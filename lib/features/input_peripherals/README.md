# Feature: Periféricos de Entrada HID (`input_peripherals`)

Inspector en vivo de teclado físico (`KeyboardListener`), ratón, trackpad, rueda de scroll y stylus (`PointerDeviceKind`).

- **Plataformas soportadas**: Android, iOS, Web, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: input_peripherals]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  flutter:
    sdk: flutter
```

- **Plugin / API**: Nativo del motor de Flutter (`Focus`, `KeyboardListener`, `Listener`). Cero plugins externos.
- **Permisos en runtime**: No requiere permisos.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: input_peripherals] Teclado, ratón y stylus vía HardwareKeyboard/Listener de Flutter. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Sin configuración nativa adicional.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: input_peripherals] UIApplicationSupportsIndirectInputEvents=true habilitado en Info.plist. -->
<dict>
</dict>
```
- **Notas iOS**: `UIApplicationSupportsIndirectInputEvents=true` en `ios/Runner/Info.plist` habilita eventos indirectos de trackpad/ratón en iPadOS.

### Desktop / Web
- Ideal para demostrar soporte Desktop y Web en Flutter.

> **Nota clave para producción**: Para capturar atajos de teclado sin perder accesibilidad, combina `Focus` + `CallbackShortcuts` + `ReadingOrderTraversalPolicy`.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`input_peripherals_feature.dart`](input_peripherals_feature.dart) |
| Estado (Cubit) | [`presentation/bloc/input_peripherals_cubit.dart`](presentation/bloc/input_peripherals_cubit.dart) |
| Vista e interactividad | [`presentation/view/input_peripherals_view.dart`](presentation/view/input_peripherals_view.dart) |
| Teoría in-app | [`theory/input_peripherals_theory.dart`](theory/input_peripherals_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/input_peripherals/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
