# Módulo de Háptica (`haptics`)

Módulo vertical autocontenido para retroalimentación háptica y vibración en el dispositivo.

## Contenido
- `domain/`: contrato `HapticsService`, patrones y utilidades de duración.
- `data/`: `RealHapticsService` implementado sobre `HapticFeedback` y `vibration`.
- `presentation/`: `HapticsCubit` y `HapticsView` con botones hápticos y generador de patrones.
- `theory/`: contenido teórico `hapticsTheoryTopic`.
- `platform/`: permiso `android.permission.VIBRATE` y `pubspec_dependencies.yaml`.

## Cómo mover este módulo a otro proyecto
1. Copia la carpeta `lib/features/haptics/` a tu proyecto.
2. Agrega `vibration: ^3.2.1` a tu `pubspec.yaml`.
3. Copia el permiso de `platform/android_permissions.xml.fragment` a tu `AndroidManifest.xml`.
4. Registra `hapticsFeature` en tu catálogo.
