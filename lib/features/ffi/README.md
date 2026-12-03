# Feature: Dart FFI y `ffigen` (`ffi`)

Invocación directa síncrona a código C nativo (`libfibonacci.so` / `fibonacci.dll`) mediante bindings tipados (`ffigen.yaml`) con selector **Hilo principal vs `Isolate.run`** y benchmark en microsegundos.

- **Plataformas soportadas**: Android, iOS, macOS, Windows, Linux
- **Búsqueda rápida en el repositorio**: `[FEATURE: ffi]`

---

## 1. Configuración en Flutter

**Dependencias (`pubspec.yaml`)**:
```yaml
dependencies:
  ffi: ^2.2.0
```

- **Plugin / API**: `ffi: ^2.2.0` + `ffigen: ^20.1.1` (dev_dependency)
- **Permisos en runtime**: No requiere permisos.

---

## 2. Configuración Nativa

### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<!-- [FEATURE: ffi] No requiere permisos en AndroidManifest.xml.
     Requiere externalNativeBuild.cmake en android/app/build.gradle.kts apuntando a platform/native/CMakeLists.txt. -->
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
</manifest>
```
- **Notas Android**: Configurar `externalNativeBuild.cmake.path = file("../../lib/features/ffi/platform/native/CMakeLists.txt")` en `android/app/build.gradle.kts`.

### iOS (`ios/Runner/Info.plist`)
```xml
<!-- [FEATURE: ffi] En iOS/macOS se enlaza libfibonacci o el símbolo C en el runner nativo. -->
<dict>
</dict>
```
- **Notas iOS**: Enlazar `fibonacci.c` en el runner Xcode o compilar como framework/símbolo estático (`DynamicLibrary.process()`).

### Desktop / Web
- En Linux y Windows `add_subdirectory("../lib/features/ffi/platform/native" ...)` ya está configurado en `linux/CMakeLists.txt` y `windows/CMakeLists.txt`. No disponible en Web.

> **Nota clave para producción**: Las llamadas FFI son síncronas: si una función C tarda >16 ms, ejecuta el binding dentro de `Isolate.run(...)` usando una **función top-level que abra `DynamicLibrary` dentro del propio Isolate trabajador** (un `DynamicLibrary` del hilo principal no puede enviarse en un mensaje entre Isolates).

---

## 3. Mapa de Archivos Clave (para presentar en vivo)

| Capa / Rol | Archivo |
| :--- | :--- |
| Manifiesto y DI | [`ffi_feature.dart`](ffi_feature.dart) |
| Bindings ffigen | [`data/fibonacci_bindings.g.dart`](data/fibonacci_bindings.g.dart) |
| Carga DynamicLibrary | [`platform/native/fibonacci_native_io.dart`](platform/native/fibonacci_native_io.dart) |
| Código fuente C | [`platform/native/fibonacci.c`](platform/native/fibonacci.c) |
| Header C (input ffigen) | [`platform/native/fibonacci.h`](platform/native/fibonacci.h) |
| CMake | [`platform/native/CMakeLists.txt`](platform/native/CMakeLists.txt) |
| Estado (Cubit) | [`presentation/bloc/ffi_cubit.dart`](presentation/bloc/ffi_cubit.dart) |
| Vista e interactividad | [`presentation/view/ffi_view.dart`](presentation/view/ffi_view.dart) |
| Teoría in-app | [`theory/ffi_theory.dart`](theory/ffi_theory.dart) |

---

## 4. Cómo reutilizar este módulo en otro proyecto

1. Copia la carpeta `lib/features/ffi/` a tu proyecto junto con el núcleo compartido `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
2. Agrega las dependencias de [`platform/pubspec_dependencies.yaml`](platform/pubspec_dependencies.yaml) a tu `pubspec.yaml`.
3. Integra los fragmentos nativos de [`platform/android/AndroidManifest.fragment.xml`](platform/android/AndroidManifest.fragment.xml) y [`platform/ios/Info.plist.fragment`](platform/ios/Info.plist.fragment) (y los registradores en `platform/native/` si existen).
4. Registra el manifiesto en tu catálogo de features (`lib/app/features_catalog.dart`).
