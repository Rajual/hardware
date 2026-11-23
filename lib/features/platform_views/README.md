# Módulo de Platform Views (`platform_views`)

Módulo vertical autocontenido para incrustar vistas nativas de Android e iOS en el árbol de Flutter mediante Hybrid Composition.

## Contenido
- `presentation/`: `PlatformViewsCubit`, `NativeView` y `PlatformViewsView`.
- `theory/`: contenido teórico `platformViewsTheoryTopic`.
- `platform/`: código nativo para Android (Kotlin) e iOS (Swift).

## Cómo mover este módulo a otro proyecto
1. Copia `lib/features/platform_views/` a tu proyecto.
2. Copia `platform/native/android/NativeViewRegistrar.kt` a tu proyecto Android.
3. Copia `platform/native/ios/NativeViewRegistrar.swift` a tu proyecto iOS.
4. Registra `platformViewsFeature` en tu catálogo.
