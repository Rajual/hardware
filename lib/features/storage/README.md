# Módulo de Almacenamiento (`storage`)

Módulo vertical autocontenido para operaciones de lectura, escritura y borrado de archivos en almacenamiento local.

## Contenido
- `domain/`: contrato `StorageService` y función de purga `deleteStorageData`.
- `data/`: `RealStorageService` implementado sobre `path_provider` con escritura atómica.
- `presentation/`: `StorageBloc` y `StorageView` para alternar entre documentos y temporal.
- `theory/`: contenido teórico `storageTheoryTopic`.
- `platform/`: fragmentos de plataforma y `pubspec_dependencies.yaml`.

## Cómo mover este módulo a otro proyecto
1. Copia la carpeta `lib/features/storage/` a tu proyecto.
2. Agrega `path_provider: ^2.1.6` a tu `pubspec.yaml`.
3. Registra `storageFeature` en tu catálogo.
