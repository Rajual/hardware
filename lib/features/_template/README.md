# Feature: _template

Plantilla base para crear un nuevo módulo de sensor en `lib/features/<feature_id>/`.

## Estructura

- `domain/`: Interfaces del servicio, entidades y reglas puras del sensor.
- `data/`: Implementación real (`Real*Service`) y adaptadores nativos.
- `presentation/`: BLoCs, vistas y widgets interactivos.
- `theory/`: Temas teóricos y fragmentos de código del sensor.
- `platform/`: Fragmentos de permisos y dependencias de `pubspec.yaml`.
- `test/`: Pruebas colocadas de dominio, datos y presentación.

## Cómo mover este sensor a otro proyecto

1. Copiar la carpeta `lib/features/<feature_id>/` completa.
2. Copiar el Shared Kernel (`lib/core/` y `lib/shared/`) si el proyecto destino no lo tiene.
3. Declarar en el `pubspec.yaml` destino las dependencias listadas en `platform/pubspec_dependencies.yaml`.
4. Copiar los permisos de `platform/android_permissions.xml.fragment` a `AndroidManifest.xml` y de `platform/ios_info_plist.fragment` a `Info.plist`.
5. Registrar `<feature_id>Feature` en `featuresCatalog` de la app receptora.
