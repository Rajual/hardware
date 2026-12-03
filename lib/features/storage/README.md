# Feature: Almacenamiento y Sandbox Local (`storage`)

Lectura, escritura y purga de archivos dentro del sandbox privado de la aplicación (documentos y caché temporal).

- **Plataformas soportadas**: Android, iOS, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: storage]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  path_provider: ^2.1.5
```

- **Plugin / API**: `path_provider: ^2.1.5`
- **Permisos en runtime**: No requiere permisos de almacenamiento externo (Scoped Storage / sandbox privado).

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: storage] Sandbox interno privado (path_provider); no requiere permisos externos. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Sin permisos adicionales en `AndroidManifest.xml`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: storage] Sandbox privado de la app; no requiere claves en Info.plist. -->
<dict>
</dict>
```
- **Notas iOS**: Sin claves adicionales en `Info.plist`.

### Desktop / Web
- Compatible con todas las plataformas Desktop; en Web no hay sistema de archivos local directo.

> **Nota clave para producción**: En Android 11+ evita pedir `READ/WRITE_EXTERNAL_STORAGE` para datos internos de la app: `path_provider` ya provee directorios aislados y sin permisos.

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`storage_feature.dart`](storage_feature.dart) |
| Dominio | [`domain/storage_service.dart`](domain/storage_service.dart) |
| Servicio Flutter real | [`data/real_storage_service.dart`](data/real_storage_service.dart) |
| Estado (BLoC) | [`presentation/bloc/storage_bloc.dart`](presentation/bloc/storage_bloc.dart) |
| Vista e interactividad | [`presentation/view/storage_view.dart`](presentation/view/storage_view.dart) |
| Teoría in-app | [`theory/storage_theory.dart`](theory/storage_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/storage/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/<plataforma>/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
