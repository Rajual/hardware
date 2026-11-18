# Requirements Document

## Introduction

La aplicación Flutter `hardware` está organizada hoy por capas técnicas: `lib/app`, `lib/core`, `lib/data`, `lib/domain` y `lib/presentation` (demos, learning, theory, widgets). El código de un mismo sensor está repartido en al menos cinco carpetas (por ejemplo, el acelerómetro vive en `lib/domain/services/accelerometer_service.dart`, `lib/data/sensors/real_accelerometer_service.dart`, `lib/presentation/demos/accelerometer/`, `lib/domain/rules/learning/tilt_rules.dart`, `lib/presentation/theory/theory_content.dart`, `lib/core/platform/support_matrix.dart`, `lib/core/di/hardware_registry.dart`, `lib/app/demo_pages.dart`, `test/**` y los manifiestos nativos de Android e iOS).

Esta funcionalidad reorganiza la aplicación por features. Cada uno de los 21 componentes de hardware definidos en `ComponentId` pasa a ser un módulo autocontenido en `lib/features/<feature_id>/`, con su dominio, datos, demo, declaración de permisos y plataforma, documentación, teoría, pruebas y registro de dependencias. Mover un sensor a otro proyecto debe consistir en copiar su carpeta y registrarlo en un único punto.

El comportamiento observable de la aplicación no cambia. La migración es una reorganización, no una reescritura. La spec `interactive-hardware-demos` está en implementación; sus reglas y widgets de aprendizaje para acelerómetro, GPS y luz se migran a sus features respectivos.

Alcance de esta spec: estructura de carpetas, kernel compartido, registro por manifiesto, migración y pruebas de arquitectura. Quedan fuera: nuevas funcionalidades de sensores, cambios visuales y cambios en las dependencias de `pubspec.yaml`.

## Glossary

- **App**: aplicación Flutter `hardware` ubicada en la raíz del repositorio.
- **Feature**: módulo autocontenido en `lib/features/<feature_id>/` que corresponde a un valor de `ComponentId`.
- **Feature_Id**: identificador en `snake_case` de un Feature (por ejemplo `accelerometer`, `light_sensor`, `platform_channels`). Coincide con el nombre del directorio.
- **Feature_Folder**: directorio `lib/features/<feature_id>/` con todo el contenido del Feature.
- **Shared_Kernel**: código compartido por varios Features, ubicado en `lib/core/` y `lib/shared/`. No contiene lógica específica de ningún sensor.
- **Feature_Manifest**: objeto Dart `FeatureManifest` declarado en `lib/features/<feature_id>/<feature_id>_feature.dart` que describe un Feature: identificador, `ComponentId`, metadatos de tarjeta, disponibilidad por plataforma, constructor de la demo, registro de dependencias, temas de teoría y declaraciones de permisos.
- **Feature_Registry**: componente de la capa `app` que recibe la lista de Feature_Manifest y, a partir de ella, construye el menú, el router, la matriz de soporte, el registro de dependencias y la teoría.
- **Features_Catalog**: archivo único `lib/app/features_catalog.dart` que contiene la lista de Feature_Manifest activos. Es el único punto de la App que importa Features.
- **Platform_Declarations**: archivos declarativos dentro de `lib/features/<feature_id>/platform/` que enumeran permisos de Android (`android.permission.*`, `uses-feature`) y claves de `Info.plist` de iOS (`NS*UsageDescription`) que el Feature necesita.
- **Manifest_Sync_Tool**: script `tool/sync_platform_declarations.dart` que lee los Platform_Declarations de todos los Features registrados y genera o verifica los bloques correspondientes en `android/app/src/main/AndroidManifest.xml` e `ios/Runner/Info.plist`.
- **Feature_Docs**: archivo `lib/features/<feature_id>/README.md`.
- **Feature_Theory**: archivo Dart dentro del Feature que declara sus `TheoryTopic`.
- **Feature_Tests**: pruebas ubicadas en `lib/features/<feature_id>/test/`, espejo de la estructura interna del Feature.
- **Architecture_Tests**: pruebas en `test/architecture/` que verifican las reglas de aislamiento y estructura de este documento.
- **Baseline_Behavior**: comportamiento observable de la App antes de la migración: tarjetas del menú, rutas, disponibilidad por plataforma, estados de las demos, textos de teoría y resultados de las pruebas existentes.
- **Sensor_Features**: los 21 Features correspondientes a `ComponentId`: `camera`, `biometrics`, `gps`, `accelerometer`, `gyroscope`, `magnetometer`, `barometer`, `connectivity`, `ble`, `nfc`, `audio`, `haptics`, `light_sensor`, `proximity`, `multi_touch`, `battery`, `storage`, `input_peripherals`, `platform_channels`, `ffi`, `platform_views`.

## Requirements

### Requirement 1: Un Feature por componente de hardware

**User Story:** As a developer, I want each hardware component to live in its own feature folder, so that I can find and change everything about one sensor in one place.

#### Acceptance Criteria

1. THE App SHALL contain exactly one Feature_Folder under `lib/features/` for each value of `ComponentId`.
2. THE Feature_Folder name SHALL equal the Feature_Id of its `ComponentId`, written in `snake_case`.
3. THE Feature_Folder SHALL contain the subdirectories `domain/`, `data/`, `presentation/`, `platform/`, `test/` and the files `README.md` and `<feature_id>_feature.dart`.
4. WHERE a Feature has no code for a subdirectory (for example `ffi` has no permissions), THE Feature_Folder SHALL still contain that subdirectory with a `.gitkeep` or a `README.md` that states the reason it is empty.
5. WHEN a new value is added to `ComponentId`, THE Architecture_Tests SHALL fail until a matching Feature_Folder exists.
6. WHEN a Feature_Folder exists without a matching `ComponentId` value, THE Architecture_Tests SHALL fail.

### Requirement 2: Contenido interno de cada Feature

**User Story:** As a developer, I want the service contract, implementation, demo and learning content of a sensor together, so that the feature can be understood without opening unrelated folders.

#### Acceptance Criteria

1. THE Feature SHALL hold in `domain/` its service interface (por ejemplo `AccelerometerService`), its entities and its pure rules (por ejemplo `tilt_rules.dart` y `peak_rules.dart` en `accelerometer`).
2. THE Feature SHALL hold in `data/` its `Real*` service implementation and its plugin-specific adapters.
3. THE Feature SHALL hold in `presentation/` its Bloc or Cubit, events, states, view, and widgets that only that Feature uses.
4. THE Feature SHALL hold in `presentation/` the learning widgets, painters and texts that only that Feature uses (por ejemplo `bubble_level` en `accelerometer`, `trail_painter` en `gps`, `level_meter` en `light_sensor`).
5. THE Feature SHALL keep the dependency direction `presentation → domain ← data` within its own folder.
6. THE `domain/` subdirectory of a Feature SHALL import only Dart core libraries (except `dart:ui` and `dart:io`), packages approved for domain code, the Shared_Kernel domain types, and other files of the same Feature.
7. THE `data/` subdirectory of a Feature SHALL be the only part of the Feature that imports hardware plugin packages (`sensors_plus`, `geolocator`, `camera`, `permission_handler` y los demás de `pubspec.yaml`).
8. IF a type is used by exactly one Feature, THEN THE type SHALL live inside that Feature_Folder.

### Requirement 3: Shared Kernel explícito

**User Story:** As a developer, I want a small, explicit shared kernel, so that I know exactly which code a copied feature depends on.

#### Acceptance Criteria

1. THE App SHALL place code used by two or more Features in `lib/core/` or `lib/shared/` and nowhere else.
2. THE Shared_Kernel SHALL contain at least: `Availability`, `AppPlatform`, `HardwareFailure`, `Result` types, `PermissionState`, `PermissionGateway` and its real implementation, `LifecycleCoordinator`, `PausableSubscription`, `UiRateLimiter`, `SecureLogger`, `app_theme`, `contrast`, `DemoScaffold`, `DemoLifecycle`, `FocusRing`, the permission flow (`PermissionFlowBloc`, `PermissionFlowGate`, `dialogo_justificacion`), and the generic learning kit (`InteractiveDemoTemplate`, `LiveChart`, `Legend`, `ExplanationPanel`, `ChallengeCard`, `FailureExplainer`, `CodeInsightCard`, `ChallengeEngine`, `SampleWindow`, `Challenge`, `FailureExplanation`, `Interpretation`, `VizPalette`).
3. THE Shared_Kernel SHALL NOT import any file under `lib/features/`.
4. THE Shared_Kernel SHALL NOT reference a `ComponentId` value or a Feature_Id in its logic, except in the `ComponentId` declaration itself.
5. THE App SHALL document in `lib/shared/README.md` the list of Shared_Kernel public APIs that Features may use, and the rule for adding code to the Shared_Kernel.
6. WHEN two or more Features need the same type that currently lives inside one Feature, THE developer SHALL move the type to the Shared_Kernel before the second Feature imports it.
7. THE Shared_Kernel SHALL include the generic sensor-stream Bloc and widgets (`SensorStreamBloc`, `sensor_demo_widgets`) that `gyroscope`, `magnetometer` and `barometer` share, as long as at least two Features use them.

### Requirement 4: Aislamiento entre Features

**User Story:** As a developer, I want features to be unable to depend on each other, so that copying one feature never drags in another.

#### Acceptance Criteria

1. THE Feature SHALL NOT import any file from another Feature_Folder, by relative path or by `package:hardware/features/<other>/` URI.
2. THE Feature SHALL import from outside its own folder only the Shared_Kernel, Flutter, Dart core and packages declared in `pubspec.yaml`.
3. THE Feature SHALL NOT import `lib/app/`.
4. THE Feature SHALL NOT import files from the legacy layer directories `lib/data/`, `lib/domain/` or `lib/presentation/` once those directories are removed.
5. IF two Features need to coordinate, THEN THE coordination SHALL happen through a Shared_Kernel type or through the Feature_Registry, not through a direct import.
6. THE Feature_Tests SHALL import only the same targets allowed for the Feature itself plus `flutter_test`, `bloc_test`, `mocktail`, `glados` and test support files that live inside the same Feature_Folder or in `test/support/shared/`.

### Requirement 5: Manifiesto de Feature

**User Story:** As a developer, I want each feature to describe itself in one manifest, so that the app can load it without hard-coded switch statements.

#### Acceptance Criteria

1. THE Shared_Kernel SHALL declare the `FeatureManifest` type with these fields: `id` (`ComponentId`), `featureId` (`String`), `card` (title, subtitle, icon, and category for the menu), `availability` (`Map<AppPlatform, Availability>`), `registerDependencies` (function that receives a `GetIt` locator and the `HardwareRegistry`), `buildDemo` (function that receives a `BuildContext` and a `GetIt` locator and returns a `Widget`), `theoryTopics` (`List<TheoryTopic>`), `permissions` (`List<PermissionRequirement>`) and `dataDeleter` (optional function that clears local data created by the Feature).
2. THE Feature SHALL expose exactly one `FeatureManifest` constant in `<feature_id>_feature.dart`.
3. THE Feature SHALL declare in its manifest the availability for each `AppPlatform` value, preserving the values currently in `lib/core/platform/support_matrix.dart`.
4. THE Feature SHALL declare in its manifest the dependencies it registers, preserving the registrations currently in `lib/core/di/hardware_registry.dart`.
5. THE Feature SHALL declare in its manifest the demo builder, preserving the Bloc or Cubit wiring currently in `lib/app/demo_pages.dart`.
6. WHERE a Feature stores local data, THE Feature SHALL declare a `dataDeleter` in its manifest, preserving the behavior currently in `lib/app/demo_data_deleters.dart`.
7. THE `FeatureManifest` SHALL be immutable and constructible in a `const` context when its fields allow it.

### Requirement 6: Registro por catálogo

**User Story:** As a developer, I want to add or remove a sensor by editing one list, so that moving a feature never requires touching menu, router or DI code.

#### Acceptance Criteria

1. THE Features_Catalog SHALL be the only file in `lib/` outside `lib/features/` that imports a file inside `lib/features/`.
2. THE Features_Catalog SHALL expose one ordered list of `FeatureManifest`, in the same order as the current menu.
3. WHEN the App starts, THE Feature_Registry SHALL register the dependencies of every manifest in the catalog without requesting any permission and without accessing hardware.
4. WHEN a manifest is present in the catalog, THE Feature_Registry SHALL expose its card in the home menu, its demo route, its theory topics and its availability, without further code changes.
5. WHEN a manifest is removed from the catalog, THE App SHALL compile and run without errors and without that Feature's card, route or theory topics.
6. IF two manifests in the catalog share the same `id` or the same `featureId`, THEN THE Feature_Registry SHALL fail at startup with an error that names the duplicated identifier.
7. IF a `ComponentId` is requested that has no manifest in the catalog, THEN THE Feature_Registry SHALL return an `unsupported` availability and THE router SHALL navigate to a not-available page instead of throwing.
8. THE Feature_Registry SHALL replace `lib/core/di/hardware_registry.dart` registrations, the `switch` in `lib/app/demo_pages.dart`, and the sensor-specific entries of `lib/core/platform/support_matrix.dart`.
9. THE Feature_Registry SHALL keep the subscription tracking and re-registration behavior of the current `HardwareRegistry` (cancelación de suscripciones en un máximo de 500 ms al reiniciar).

### Requirement 7: Permisos y declaraciones de plataforma por Feature

**User Story:** As a developer, I want each sensor to declare its own permissions, so that copying the folder tells me which manifest entries I must add in the target project.

#### Acceptance Criteria

1. THE Feature SHALL contain in `platform/` a file `android_permissions.xml.fragment` that lists the Android `uses-permission` and `uses-feature` entries the Feature requires.
2. THE Feature SHALL contain in `platform/` a file `ios_info_plist.fragment` that lists the iOS `Info.plist` keys and their Spanish usage descriptions that the Feature requires.
3. THE Feature SHALL contain in `platform/README.md` the list of any native code files (Kotlin, Swift, Pigeon, Gradle or Podfile changes) the Feature needs, with the path where each file must be placed in the host project.
4. THE `FeatureManifest.permissions` list SHALL contain one `PermissionRequirement` for each runtime permission the Feature requests, including the mapping to the `permission_handler` permission currently in `lib/data/permissions/permission_mapping.dart`.
5. WHEN `dart run tool/sync_platform_declarations.dart --check` runs, THE Manifest_Sync_Tool SHALL exit with a non-zero code if `AndroidManifest.xml` or `Info.plist` lacks any entry declared by a registered Feature.
6. WHEN `dart run tool/sync_platform_declarations.dart --check` runs, THE Manifest_Sync_Tool SHALL report every entry in the managed block of `AndroidManifest.xml` or `Info.plist` that no registered Feature declares.
7. WHEN `dart run tool/sync_platform_declarations.dart` runs without `--check`, THE Manifest_Sync_Tool SHALL regenerate the managed block of both files from the union of all fragments, and SHALL keep entries shared by several Features only once.
8. THE Manifest_Sync_Tool SHALL leave untouched every line of `AndroidManifest.xml` and `Info.plist` outside its managed block.
9. WHEN the Manifest_Sync_Tool runs twice in a row without changes to fragments, THE second run SHALL produce no file modifications (idempotence).
10. THE current declarations in `AndroidManifest.xml` and `Info.plist` SHALL remain equivalent after migration: the set of permissions, features and usage keys SHALL equal the set before migration.
11. THE existing `test/architecture/platform_config_test.dart` checks SHALL continue to pass.
12. WHERE a permission is shared by several Features (por ejemplo `ACCESS_FINE_LOCATION` en `gps` y `ble`), THE Feature SHALL declare it in its own fragment, and the sync tool SHALL deduplicate it.

### Requirement 8: Documentación por Feature

**User Story:** As a developer, I want each sensor to carry its own documentation, so that I can understand and port it without reading the whole project.

#### Acceptance Criteria

1. THE Feature_Docs SHALL be written in Spanish and contain these sections: Propósito, Plataformas soportadas, Permisos, Dependencias de `pubspec.yaml`, Dependencias del Shared_Kernel, Estructura de carpetas, Cómo registrar el Feature, Cómo mover el Feature a otro proyecto, Pruebas.
2. THE Feature_Docs SHALL list every `pubspec.yaml` package the Feature imports, derived from its imports.
3. THE Feature_Docs SHALL list every Shared_Kernel file the Feature imports.
4. THE Architecture_Tests SHALL fail IF the package list or Shared_Kernel list in a Feature_Docs differs from the imports found in the Feature_Folder.
5. THE App SHALL contain `lib/features/README.md` that explains the feature-first structure, the Feature_Folder template, the import rules and the steps to add, remove and move a Feature.
6. THE Feature_Theory SHALL contain the `TheoryTopic` entries of that Feature, taken from the current `lib/presentation/theory/theory_content.dart`, with unchanged text.
7. THE Shared_Kernel SHALL keep the `TheoryTopic` entity and the theory page, and the theory page SHALL read topics from the Feature_Registry.
8. WHERE a theory topic does not correspond to a single sensor (por ejemplo, un tema transversal), THE topic SHALL live in the Feature to which its `relatedDemo` points.

### Requirement 9: Demo y navegación por Feature

**User Story:** As a user, I want the app to work as before, so that the reorganization does not change what I see.

#### Acceptance Criteria

1. THE App SHALL show on the home page one card per manifest in the catalog, in the same order, with the same title, subtitle, icon and availability as before the migration.
2. WHEN the user opens a demo, THE App SHALL navigate to the same route path as before the migration.
3. WHEN the user opens the theory for a demo, THE App SHALL navigate to `/theory?topic=<topic_id>` with the same topic identifiers as before the migration.
4. THE Feature demo view SHALL use `DemoScaffold` from the Shared_Kernel.
5. THE Feature demo view SHALL receive its service dependencies from the locator through its manifest `buildDemo`, and SHALL NOT call `GetIt` directly.
6. THE App SHALL keep the permission justification flow, lifecycle pausing and high-contrast behavior of the current demos.
7. THE existing "debug permissions" page SHALL read the permission list from the manifests instead of from a hard-coded list.

### Requirement 10: Migración que preserva el comportamiento

**User Story:** As a maintainer, I want the migration to be verifiable, so that I can trust that nothing regressed.

#### Acceptance Criteria

1. WHEN the migration of a Feature completes, THE App SHALL pass `flutter analyze` with no new warnings.
2. WHEN the migration of a Feature completes, THE App SHALL pass the full test suite with the same number or more tests than before and with no test removed without a migrated equivalent.
3. THE migration SHALL move files with `git mv` semantics so that file history is preserved.
4. THE migration SHALL proceed Feature by Feature, and WHILE some Features remain in the legacy layer directories, THE App SHALL compile and pass its tests after each Feature is migrated.
5. THE migration SHALL start by creating the Shared_Kernel, `FeatureManifest`, Feature_Registry and the Architecture_Tests, then migrate a pilot Feature (`accelerometer`), then the remaining Features.
6. WHERE a legacy file is used by several Features, THE migration SHALL move it to the Shared_Kernel, not duplicate it.
7. WHEN all Features are migrated, THE App SHALL contain no file under `lib/data/`, `lib/domain/` or `lib/presentation/` other than directories explicitly kept for the Shared_Kernel, and the legacy directories SHALL be removed.
8. THE migration SHALL preserve the content of the in-progress `interactive-hardware-demos` work: its learning rules, cubits, widgets and tests for accelerometer, GPS and light SHALL move into their Features without changes in behavior, and its `tasks.md` SHALL be updated with the new file paths.
9. THE migration SHALL NOT change dependency versions in `pubspec.yaml`.
10. THE migration SHALL snapshot the Baseline_Behavior before the first move (list of routes, cards, availability matrix, and theory topic identifiers) and SHALL verify equality with the same snapshot after the last move.
11. THE existing specs `native-hardware-showcase-app`, `hardware-real-only-refactor` and `interactive-hardware-demos` SHALL receive a note in their documents that file paths changed, pointing to this spec.

### Requirement 11: Pruebas colocadas por Feature

**User Story:** As a developer, I want each sensor's tests inside its folder, so that copying the folder also copies the tests that prove it works.

#### Acceptance Criteria

1. THE Feature_Tests SHALL live in `lib/features/<feature_id>/test/` and SHALL mirror the layout `domain/`, `data/`, `presentation/` of the Feature.
2. THE Feature_Tests SHALL include the tests that exist today for that Feature (por ejemplo, `accelerometer_bloc_test.dart`, `accelerometer_view_test.dart`, `tilt_and_peak_properties_test.dart`, `mock_accelerometer_service.dart`).
3. THE Feature SHALL keep its mocks and generators for tests inside `lib/features/<feature_id>/test/support/`.
4. THE Shared_Kernel tests SHALL stay in `test/` and SHALL cover only Shared_Kernel code.
5. WHEN `flutter test` runs on `test/` and on `lib/features/`, THE CI workflow in `.github/workflows/ci.yml` SHALL execute both sets.
6. WHEN `flutter test lib/features/<feature_id>/test` runs, THE test run SHALL pass with only the Feature_Folder and the Shared_Kernel present.
7. THE Feature_Tests SHALL be excluded from the release build, and THE App SHALL NOT import any file under `lib/features/*/test/` from non-test code.
8. THE Architecture_Tests SHALL fail IF a test file in `test/` outside `test/architecture/`, `test/support/shared/` or the Shared_Kernel mirror imports a Feature internal file other than its manifest.

### Requirement 12: Pruebas de arquitectura que imponen el aislamiento

**User Story:** As a maintainer, I want automated checks for the structure rules, so that the isolation does not erode over time.

#### Acceptance Criteria

1. THE Architecture_Tests SHALL fail IF any Feature imports another Feature (Requirement 4.1).
2. THE Architecture_Tests SHALL fail IF the Shared_Kernel imports any file under `lib/features/` (Requirement 3.3).
3. THE Architecture_Tests SHALL fail IF a file outside `lib/features/`, other than the Features_Catalog and the tests, imports a file under `lib/features/` (Requirement 6.1).
4. THE Architecture_Tests SHALL fail IF a Feature `domain/` file imports Flutter UI, `dart:ui`, `dart:io`, a plugin package, the Feature `data/` or the Feature `presentation/` (Requirement 2.6).
5. THE Architecture_Tests SHALL fail IF a file outside a Feature `data/` imports a hardware plugin package listed in `pubspec.yaml` (Requirement 2.7).
6. THE Architecture_Tests SHALL fail IF a Feature_Folder lacks any required file or subdirectory of Requirement 1.3.
7. THE Architecture_Tests SHALL fail IF a Feature_Folder lacks a manifest constant, or IF the catalog does not include the manifest of every Feature_Folder.
8. THE Architecture_Tests SHALL fail IF a Feature_Docs lacks any required section of Requirement 8.1.
9. THE Architecture_Tests SHALL print for each violation the offending file path, the import URI and the rule that was broken.
10. THE Architecture_Tests SHALL detect imports written as relative paths, as `package:hardware/...` URIs, and as `export` directives.
11. THE existing tests `import_rules_test.dart`, `startup_isolation_test.dart`, `pubspec_dependencies_test.dart` and `code_insight_sources_test.dart` SHALL be updated to the new paths, keeping their checks.
12. FOR ALL synthetic file trees generated with a random set of Features, imports and violations, THE import-checker function SHALL report exactly the set of illegal imports that were inserted (property of correctness of the checker).

### Requirement 13: Prueba de portabilidad

**User Story:** As a developer, I want proof that a feature can be copied alone, so that the "copy the folder" promise is tested and not assumed.

#### Acceptance Criteria

1. THE repository SHALL contain a tool `tool/check_feature_portability.dart` that receives a Feature_Id.
2. WHEN `dart run tool/check_feature_portability.dart <feature_id>` runs, THE tool SHALL create a temporary Flutter project that contains only the Shared_Kernel and the Feature_Folder of `<feature_id>`, plus a catalog with that single manifest.
3. WHEN the temporary project is created, THE tool SHALL run `flutter analyze` and `flutter test lib/features/<feature_id>/test` on it, and SHALL report the result.
4. IF analysis or tests fail in the temporary project, THEN THE tool SHALL exit with a non-zero code and print the failing output.
5. THE tool SHALL delete the temporary project when it finishes, successful or not.
6. THE CI workflow SHALL run the portability check for at least the pilot Feature `accelerometer` and for one Feature with permissions (`gps`).
7. WHEN `dart run tool/check_feature_portability.dart` runs without arguments, THE tool SHALL run the check for every Feature in the catalog.

### Requirement 14: Dependencias del `pubspec.yaml` por Feature

**User Story:** As a developer, I want to know which packages each feature needs, so that I can add them to the target project when I copy a feature.

#### Acceptance Criteria

1. THE Feature SHALL declare in `platform/pubspec_dependencies.yaml` the list of packages and version constraints it uses, matching the constraints in the root `pubspec.yaml`.
2. WHEN the Architecture_Tests run, THE Architecture_Tests SHALL fail IF a Feature imports a package that is absent from its `platform/pubspec_dependencies.yaml`.
3. WHEN the Architecture_Tests run, THE Architecture_Tests SHALL fail IF a package listed in `platform/pubspec_dependencies.yaml` has a version constraint that differs from the root `pubspec.yaml`.
4. THE root `pubspec.yaml` SHALL continue to contain the union of the packages of all Features.

### Requirement 15: Código nativo propio del Feature

**User Story:** As a developer, I want features with native code (platform channels, FFI, platform views) to keep their native sources next to the Dart code, so that the copy is complete.

#### Acceptance Criteria

1. WHERE a Feature uses native code (`platform_channels`, `ffi`, `platform_views`), THE Feature_Folder SHALL contain a `platform/native/` directory with a copy-ready reference of the Kotlin, Swift, C or Pigeon sources the Feature requires.
2. WHERE a Feature has native sources in `android/` or `ios/`, THE `platform/README.md` SHALL list the file paths of the source of truth and the target paths for the host project.
3. WHEN `dart run tool/sync_platform_declarations.dart --check` runs, THE Manifest_Sync_Tool SHALL fail IF a native reference file in `platform/native/` differs from the file in `android/` or `ios/` that it documents.
4. THE Pigeon input file and generated Dart code of `device_info` SHALL live inside the `platform_channels` Feature_Folder.
5. THE FFI sources (`fibonacci_dart.dart`, `fibonacci_native*.dart`) SHALL live inside the `ffi` Feature_Folder.
6. THE Platform View registrar and `native_view.dart` SHALL live inside the `platform_views` Feature_Folder.

### Requirement 16: Compatibilidad con el arranque y el ciclo de vida

**User Story:** As a user, I want the app to start quickly and safely, so that the new registration mechanism does not request permissions or access hardware at launch.

#### Acceptance Criteria

1. WHEN the App starts, THE Feature_Registry SHALL NOT call any hardware API and SHALL NOT request any permission.
2. WHEN the App starts, THE Feature_Registry SHALL register services as lazy singletons so that a service is created on first use.
3. THE `startup_isolation_test.dart` test SHALL verify that, with all manifests registered, no plugin call occurs during startup.
4. WHEN the application goes to background, THE LifecycleCoordinator SHALL pause the subscriptions of the open demo, as it does before the migration.
5. THE Feature SHALL release its subscriptions and controllers when its demo closes.

### Requirement 17: Guía de migración y plantilla para nuevos Features

**User Story:** As a developer, I want a template and a guide, so that I can create a new sensor feature consistently.

#### Acceptance Criteria

1. THE repository SHALL contain `lib/features/_template/` with the Feature_Folder skeleton, a manifest example, a README template and test examples, and THE Architecture_Tests SHALL ignore `_template` for the `ComponentId` match of Requirement 1.
2. THE repository SHALL contain `docs/feature-first-guide.md`, in Spanish, with the steps to create, register, remove and move a Feature.
3. THE `docs/feature-first-guide.md` SHALL include the mapping of every legacy path to its new location for the migrated files.
4. THE repository `README.md` SHALL link to `docs/feature-first-guide.md` and describe the feature-first structure.
