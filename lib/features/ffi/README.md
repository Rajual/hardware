# Módulo FFI (`ffi`)

Módulo vertical autocontenido para llamadas directas a funciones en C mediante `dart:ffi`.

## Contenido
- `domain/`: contrato `FibonacciService` y modelo `FibonacciResult`.
- `data/`: `RealFibonacciService`, `fibDart` y enlace dinámico `loadNativeFib`.
- `presentation/`: `FfiCubit` y `FfiView` comparativa de rendimiento.
- `theory/`: contenido teórico `ffiTheoryTopic`.
- `platform/`: código fuente C (`fibonacci.c`), encabezados y `CMakeLists.txt`.

## Cómo mover este módulo a otro proyecto
1. Copia `lib/features/ffi/` a tu proyecto.
2. Agrega `ffi: ^2.1.3` a tu `pubspec.yaml`.
3. Integra `platform/native/CMakeLists.txt` en el build nativo de Android (`build.gradle`), Linux o Windows.
4. Registra `ffiFeature` en tu catálogo.
