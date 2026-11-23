# Fragmentos de plataforma para FFI

Este módulo incluye el código C fuente y CMakeLists en `native/`:
- `fibonacci.c`
- `fibonacci.h`
- `CMakeLists.txt`

En Android, se compila con NDK vía `externalNativeBuild` en `android/app/build.gradle`.
En Linux/Windows, se compila con CMake en el runner correspondiente.
En iOS/macOS, se enlaza directamente en el Runner de Xcode.
