# Feature: `_template`

Plantilla base para crear un nuevo módulo vertical de hardware siguiendo la arquitectura Feature-First del proyecto.

## Estructura canónica

```text
lib/features/<feature_id>/
├── domain/
├── data/
├── presentation/
│   ├── bloc/
│   └── view/
├── theory/
├── platform/
│   ├── pubspec_dependencies.yaml
│   ├── android/AndroidManifest.fragment.xml
│   ├── ios/Info.plist.fragment
│   └── native/ # Opcional: Kotlin / Swift / C
├── <feature_id>_feature.dart
└── README.md
```

## Cómo crear un nuevo feature
1. Copiar `lib/features/_template/` a `lib/features/<feature_id>/`.
2. Asegurar que el proyecto cuente con el núcleo compartido `lib/core/`.
3. Declarar dependencias y fragmentos nativos en `platform/` y etiquetar las entradas raíz con `[FEATURE: <feature_id>]`.
4. Registrar el `FeatureManifest` en `lib/app/features_catalog.dart` y ejecutar `dart run tool/check_feature_portability.dart` y `dart run tool/sync_platform_declarations.dart --check`.
