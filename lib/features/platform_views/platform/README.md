# Fragmentos de plataforma para Platform Views

Este módulo contiene:
- `native/android/NativeViewRegistrar.kt`: registrador de la vista nativa de Android (`TextView` coloreado).
- `native/ios/NativeViewRegistrar.swift`: registrador de la vista nativa de iOS (`UILabel` coloreado).

Ambas vistas responden al tipo `hardware/native_view` y aceptan `color` y `text`.
