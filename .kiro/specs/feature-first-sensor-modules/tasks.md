# Implementation Plan: feature-first-sensor-modules

## Overview

Reorganiza la app Flutter `hardware` de capas técnicas a 21 módulos verticales en `lib/features/<feature_id>/`, con un `FeatureManifest` por feature, un catálogo único (`lib/app/features_catalog.dart`) y un `FeatureRegistry` que construye menú, rutas, DI, disponibilidad, teoría y permisos. La implementación está en Dart (el diseño ya usa código Dart). El orden es: línea base, kernel, manifiesto, registro y guardas de arquitectura; piloto `accelerometer`; resto de features; herramientas; documentación; limpieza; checkpoint final.

Reglas transversales para cada tarea de migración:
- Mover con `git mv` para conservar historial (Req. 10.3).
- Terminar con `flutter analyze` sin advertencias nuevas y con igual o mayor número de pruebas que la línea base (Req. 10.1, 10.2, 10.4).
- No tocar versiones en `pubspec.yaml` (Req. 10.9).
- Si un archivo lo usan 2 o más features, promoverlo al kernel antes de moverlo (Req. 3.6, 10.6).

## Tasks

- [ ] 1. Línea base, kernel compartido, manifiesto y registro
  - [-] 1.1 Generar la instantánea de comportamiento base
    - Crear un generador de prueba que escriba `test/architecture/baseline/behavior_baseline.json` con tarjetas (id, título, subtítulo, ícono, categoría), rutas `/demo/<id.name>`, matriz de disponibilidad 21×6 y temas de teoría (id, `relatedDemo`, hash sha256 del texto), tomados del código legado actual
    - Crear `test/architecture/behavior_baseline_test.dart` que compare la instantánea con el estado actual (se reutilizará al final contra el registro y el catálogo)
    - Ejecutar `flutter analyze` y `flutter test` y anotar el número de pruebas en un comentario del archivo de prueba o en `docs/` temporal para la comparación posterior
    - _Requirements: 10.2, 10.10_
  - [~] 1.2 Crear `lib/shared/` y mover los tipos del kernel
    - `git mv` de `ComponentId` a `lib/shared/feature/component_id.dart`; `Availability`, `AppPlatform`, `HardwareFailure`, `Result`, `PermissionState`, `TheoryTopic` a `lib/shared/domain/`
    - Mover `PermissionGateway`, `RealPermissionGateway`, `permission_mapping`, `PermissionFlowBloc/Gate` y `dialogo_justificacion` a `lib/shared/permissions/`
    - Mover `DemoScaffold`, `DemoLifecycle`, `FocusRing` a `lib/shared/widgets/`; kit de aprendizaje genérico a `lib/shared/learning/`; `home`, `theory` (entidad y página) y `debug_permissions` a `lib/shared/`
    - Mantener `lib/core/` para `lifecycle`, `rate`, `logging`, `theme`, `platform`, `di`
    - Actualizar todos los imports (código y pruebas) y mover las pruebas del kernel a espejo en `test/`
    - Crear `lib/shared/README.md` inicial con la regla de promoción
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 10.3, 10.4, 10.5_
  - [~] 1.3 Declarar `FeatureManifest` y tipos asociados
    - Crear `lib/shared/feature/feature_manifest.dart` con `FeatureManifest`, `FeatureCard`, `PermissionRequirement`, `FeatureRegistrationContext`, typedefs `DependencyRegistrar`, `DemoBuilder`, `DataDeleter`
    - Crear `featureIdOf(ComponentId)` como función pura (snake_case) en `lib/shared/feature/`
    - Garantizar inmutabilidad y construcción `const`
    - _Requirements: 5.1, 5.7, 1.2_
  - [~] 1.4 Implementar `FeatureRegistry` conviviendo con `HardwareRegistry`
    - Crear `lib/app/feature_registry.dart` con `manifests`, `manifestOf`, `availabilityOf`, `theoryTopics`, `permissions`, `register`, `unregisterAll`, `updateAvailability`, `track`, `untrack`, `addLazy`, `cancelSubscriptions` (500 ms), `dispose`
    - Lanzar `DuplicateFeatureError(identifier)` si dos manifiestos comparten `id` o `featureId`
    - Crear `registerKernelDependencies` (incluye `PermissionGateway`) y hacer que el registro legado complete los componentes sin manifiesto
    - Registrar solo `registerLazySingleton`, sin llamadas a plugins ni permisos al arrancar
    - _Requirements: 6.3, 6.6, 6.7, 6.8, 6.9, 16.1, 16.2_
  - [~] 1.5 Catálogo, rutas y páginas dirigidas por el registro
    - Crear `lib/app/features_catalog.dart` con lista vacía `featuresCatalog` y `lib/app/routes.dart` con `demoPath` (`/demo/${id.name}`) y `theoryPath` (`/theory?topic=<id>`)
    - Hacer que `buildRouter` itere `registry.manifests`, con fallback legado para componentes sin manifiesto, y agregar la ruta comodín con `FeatureUnavailablePage` (texto en español, botón volver)
    - Hacer que `HomePage`/`HomeBloc`, `TheoryPage` y `PermissionsDebugPage` lean tarjetas, temas y permisos del registro, completando con la fuente legada mientras haya features sin migrar
    - Reemplazar `topicForDemo` por búsqueda por `relatedDemo` en `registry.theoryTopics`; recorrer `manifest.dataDeleter` además de `demo_data_deleters.dart`
    - Actualizar `lib/main.dart` y `lib/app/app.dart` para crear `FeatureRegistry(featuresCatalog)`
    - _Requirements: 6.1, 6.2, 6.4, 6.5, 6.7, 8.7, 9.1, 9.2, 9.3, 9.7, 5.6_
  - [~] 1.6 Escribir property test del registro: orden y sin añadidos
    - **Property 5: El registro refleja el catálogo en orden y sin añadidos**
    - Crear `test/app/feature_registry_properties_test.dart` con generador `Any.manifestList` (manifiestos falsos, fábricas con contadores), mínimo 100 iteraciones, comentario `Feature: feature-first-sensor-modules, Property 5`
    - **Validates: Requirements 6.2, 6.4, 6.5, 9.1, 9.7**
  - [~] 1.7 Escribir property test de identificadores duplicados
    - **Property 6: Los identificadores duplicados hacen fallar el arranque**
    - **Validates: Requirements 6.6**
  - [~] 1.8 Escribir property test de componente sin manifiesto
    - **Property 7: Un componente sin manifiesto es `unsupported`**
    - **Validates: Requirements 6.7**
  - [~] 1.9 Escribir property test de registro perezoso
    - **Property 8: El arranque no ejecuta fábricas y el registro es perezoso**
    - **Validates: Requirements 6.3, 16.1, 16.2, 16.3**

- [ ] 2. Guardas de arquitectura
  - [~] 2.1 Implementar el verificador de imports puro
    - Crear `test/architecture/support/import_checker.dart` con `ZoneKind`, `SourceFile`, `Violation`, `ImportPolicy` (`featureIds`, `pluginPackages`, `kernelPluginAllowlist`, `legacyRemoved`), `resolveImport`, `zoneOf`, `checkImports`, `describe`
    - Implementar las reglas R2.5, R2.6, R2.7, R3.3, R4.1, R4.2, R4.3, R4.4, R4.6, R6.1, R9.5, R11.7, R11.8
    - Detectar imports relativos, `package:hardware/...` y `export` con la misma expresión regular que `import_rules_test.dart`
    - Definir `kernelPluginAllowlist` con `real_permission_gateway.dart`, `permission_mapping.dart` y `sensor_stream_adapter.dart`
    - _Requirements: 2.5, 2.6, 2.7, 3.3, 4.1, 4.2, 4.3, 4.4, 4.6, 6.1, 9.5, 11.7, 11.8, 12.1, 12.2, 12.3, 12.4, 12.5, 12.9, 12.10_
  - [~] 2.4 Implementar verificadores de estructura, documentación, pubspec y nativo
    - Crear en `test/architecture/support/`: `folderDiff`, `checkStructure`, `checkDocs`, `checkPubspecDeps`, `checkNativeReferences` como funciones puras
    - `folderDiff` ignora `_template`; `checkDocs` exige las 9 secciones en orden y extrae listas de paquetes y archivos del kernel por expresión regular
    - _Requirements: 1.1, 1.3, 1.4, 1.5, 1.6, 8.1, 8.2, 8.3, 8.4, 12.6, 12.7, 12.8, 14.2, 14.3, 14.4, 15.3, 17.1_
  - [~] 2.2 Escribir property test del verificador de imports
    - **Property 3: El verificador de imports informa exactamente las violaciones insertadas**
    - Crear `test/architecture/import_checker_properties_test.dart` con generadores `Any.featureId`, `Any.syntheticTree`, `Any.violationInsertion` (incluye imports legales parecidos a violaciones)
    - **Validates: Requirements 2.5, 2.6, 2.7, 3.3, 4.1, 4.2, 4.3, 4.4, 4.6, 6.1, 9.5, 11.7, 11.8, 12.1, 12.2, 12.3, 12.4, 12.5, 12.10, 12.12**
  - [~] 2.3 Escribir property test de la descripción de violaciones
    - **Property 4: Cada violación se describe con archivo, import y regla**
    - **Validates: Requirements 12.9**
  - [~] 2.5 Escribir property test de correspondencia de carpetas
    - **Property 1: Correspondencia entre `ComponentId` y carpetas de features**
    - Crear `test/architecture/structure_checker_properties_test.dart`
    - **Validates: Requirements 1.1, 1.2, 1.5, 1.6, 17.1**
  - [~] 2.6 Escribir property test del verificador de estructura
    - **Property 2: El verificador de estructura informa exactamente lo que falta**
    - **Validates: Requirements 1.3, 1.4, 8.1, 12.6, 12.7, 12.8**
  - [~] 2.7 Escribir property test de documentación y dependencias
    - **Property 13: Documentación y dependencias coinciden con los imports**
    - Crear `test/architecture/docs_deps_checker_properties_test.dart`
    - **Validates: Requirements 8.2, 8.3, 8.4, 14.2, 14.3, 14.4**
  - [~] 2.8 Escribir property test de referencias nativas
    - **Property 14: Las referencias nativas se comparan con su fuente**
    - **Validates: Requirements 15.3**
  - [~] 2.9 Guardas sobre el repositorio real y plantilla `_template`
    - Crear `test/architecture/repo_guards_test.dart` que construya `RepoSnapshot` de `lib/`, `test/`, `tool/` y alimente los verificadores, con la lista `migratedFeatures` (vacía al inicio) y el flag `legacyRemoved: false`
    - Imprimir por violación archivo, URI y regla; verificar que el catálogo incluye el manifiesto de cada feature migrado y que el kernel no referencia `ComponentId` salvo en su declaración
    - Crear `lib/features/_template/` con esqueleto (`domain/`, `data/`, `presentation/`, `platform/`, `test/`, `README.md` plantilla, manifiesto de ejemplo, pruebas de ejemplo) y `lib/features/README.md` mínimo
    - Actualizar `import_rules_test.dart`, `startup_isolation_test.dart`, `pubspec_dependencies_test.dart` y `code_insight_sources_test.dart` a los nuevos paths del kernel manteniendo sus comprobaciones; verificar que `platform_config_test.dart` sigue verde
    - _Requirements: 1.5, 1.6, 3.4, 12.6, 12.7, 12.9, 12.11, 17.1, 7.11_

- [~] 3. Checkpoint - Kernel, registro y guardas
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 4. Feature piloto: `accelerometer`
  - [~] 4.1 Mover el código de `accelerometer` a su Feature_Folder
    - `git mv` a `lib/features/accelerometer/`: `domain/` (`accelerometer_service`, `accel_sample`, `tilt_rules`, `peak_rules`), `data/real_accelerometer_service.dart`, `presentation/` (bloc, view, `bubble_level`, `bubble_level_painter`, `indicador_acelerometro`)
    - Dejar `sensor_stream_adapter.dart` en `lib/shared/sensor_stream/` si lo usan varios features (promoción)
    - Revisar archivos compartidos de reglas de aprendizaje (`challenge_catalog.dart`, `learning_constants.dart`) y dividir las constantes de acelerómetro hacia el feature
    - Actualizar imports; respetar `presentation → domain ← data`
    - _Requirements: 1.1, 1.2, 2.1, 2.2, 2.3, 2.4, 2.5, 2.8, 3.6, 10.3, 10.6, 10.8_
  - [~] 4.2 Crear manifiesto, teoría, plataforma y documentación
    - Crear `accelerometer_feature.dart` con una única constante `accelerometerFeature` (card, disponibilidad idéntica a `support_matrix.dart`, `registerDependencies` con `c.addLazy<AccelerometerService>`, `buildDemo` con el wiring de `demo_pages.dart`, teoría, permisos)
    - Crear `theory/accelerometer_theory.dart` con los `TheoryTopic` de `theory_content.dart` sin cambiar texto
    - Crear `platform/android_permissions.xml.fragment`, `ios_info_plist.fragment`, `pubspec_dependencies.yaml` (restricciones idénticas al `pubspec.yaml` raíz) y `platform/README.md`
    - Crear `README.md` en español con las 9 secciones y listas de paquetes y archivos del kernel derivadas de los imports
    - Añadir el manifiesto al `features_catalog.dart` y quitar las entradas de acelerómetro de `hardware_registry.dart`, `support_matrix.dart`, `demo_pages.dart`, `theory_content.dart`
    - _Requirements: 1.3, 5.2, 5.3, 5.4, 5.5, 6.2, 7.1, 7.2, 7.3, 7.4, 7.12, 8.1, 8.2, 8.3, 8.6, 8.8, 9.4, 9.5, 14.1_
  - [~] 4.3 Mover pruebas colocadas del piloto
    - `git mv` a `lib/features/accelerometer/test/{domain,data,presentation}/`: `accelerometer_bloc_test`, `accelerometer_view_test`, `tilt_and_peak_properties_test` y demás de acelerómetro
    - Mover `mock_accelerometer_service.dart` a `lib/features/accelerometer/test/support/`; `mock_permission_gateway.dart` queda en `test/support/shared/`
    - Verificar que `flutter test lib/features/accelerometer/test` pasa y que el total de pruebas no baja
    - _Requirements: 11.1, 11.2, 11.3, 11.6, 4.6, 10.2_
  - [~] 4.4 Activar guardas para el piloto y verificar la línea base
    - Añadir `accelerometer` a `migratedFeatures` y confirmar que estructura, imports, docs y pubspec pasan
    - Ejecutar `behavior_baseline_test.dart` y confirmar igualdad de tarjetas, rutas, disponibilidad y teoría
    - _Requirements: 10.4, 10.10, 12.6, 12.7, 12.8, 14.2_

- [~] 5. Checkpoint - Piloto `accelerometer`
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 6. Migración del resto de features
  - [~] 6.1 Analizar y promover archivos compartidos
    - Revisar uso de `decision_rules`, `card_rules`, `layout`, `validators`, `sensor_display`, `environment_display`, `deletion_report`, `learning/chart_mapping`, `failure_rules`, `challenge_catalog`, `interpretation_rules`, `learning_constants`
    - Mover al kernel los usados por 2 o más features; dejar en su feature los de uno solo; documentar cada decisión en `lib/shared/README.md`
    - Mover `SensorStreamBloc`, `sensor_demo_widgets` y `sensor_stream_adapter` a `lib/shared/sensor_stream/`
    - _Requirements: 3.6, 3.7, 10.6_
  - [~] 6.2 Migrar `battery`, `haptics` y `storage`
    - Para cada uno: `git mv` de dominio, `Real*`, bloc/cubit, vista y reglas propias (`deletion_report` o `dataDeleter` de `storage` según 6.1); manifiesto, teoría, fragmentos de plataforma, `pubspec_dependencies.yaml`, README, pruebas colocadas y dobles
    - Añadir a catálogo y `migratedFeatures`; quitar entradas de archivos centrales; declarar `dataDeleter` donde se guarden datos locales
    - _Requirements: 1.1, 1.3, 1.4, 2.1, 2.2, 2.3, 5.2, 5.3, 5.4, 5.5, 5.6, 7.1, 7.2, 7.4, 8.1, 8.6, 11.1, 11.2, 11.3, 14.1_
  - [~] 6.3 Migrar `ffi`, `platform_views` y `platform_channels`
    - Mover `fibonacci_*` a `ffi`, `native_view.dart` y registrador a `platform_views`, canales `DeviceInfoChannel`, `NativeTickerChannel`, Pigeon y `federated_plugins_card` a `platform_channels`
    - Crear `platform/native/` con referencias copiables de Kotlin, Swift, C y Pigeon, y tabla de rutas de origen y destino en `platform/README.md`; en `ffi` los fragmentos de permisos quedan vacíos con motivo documentado
    - Manifiestos, teoría, README, pruebas colocadas y registro en catálogo y `migratedFeatures`
    - _Requirements: 1.4, 15.1, 15.2, 15.4, 15.5, 15.6, 7.3, 5.2, 8.1, 11.1, 11.2_
  - [~] 6.4 Migrar `multi_touch`, `input_peripherals` y `proximity`
    - `multi_touch` incluye `pointer_state`, `pointer_rules`, `refresh_rate_cubit` y `demos/multitouch/**` (la carpeta se llama `multi_touch`)
    - Manifiestos, teoría, plataforma, README, pruebas y catálogo
    - _Requirements: 1.2, 2.1, 2.3, 2.4, 5.2, 8.1, 11.1, 11.2_
  - [~] 6.5 Migrar `light_sensor` conservando `interactive-hardware-demos`
    - Mover `light_sensor_service`, `light_rules`, `real_light_sensor_service`, `level_meter*` y `demos/light/**` a `light_sensor`; mantener reglas, cubits, widgets y pruebas sin cambios de comportamiento
    - Dividir constantes de luz de `learning_constants.dart` hacia el feature
    - _Requirements: 1.2, 2.4, 10.8, 5.2, 8.1, 11.1, 11.2_
  - [~] 6.6 Migrar `gyroscope`, `magnetometer` y `barometer`
    - Cada uno con su servicio, `Real*`, bloc y vista; usar `SensorStreamBloc` y `sensor_demo_widgets` desde `lib/shared/sensor_stream/`
    - Manifiestos, teoría, plataforma, README, pruebas colocadas y catálogo
    - _Requirements: 3.7, 2.2, 2.3, 5.2, 8.1, 11.1, 11.2_
  - [~] 6.7 Migrar `gps` conservando `interactive-hardware-demos`
    - Mover `gps_service`, `ip_location_service`, `geo_position`, `accuracy_level`, `distance_rules`, `trail_rules`, `real_gps_service`, `http_ip_location_service`, `trail_cubit`, `trail_painter`, `trail_view`, `demos/gps/**`
    - Fragmentos de ubicación (Android y textos iOS copiados literalmente de `Info.plist`) y `pubspec_dependencies.yaml`
    - Manifiesto con `PermissionRequirement` de ubicación; teoría, README, pruebas y catálogo
    - _Requirements: 2.1, 2.2, 2.4, 7.1, 7.2, 7.4, 7.12, 10.8, 5.2, 8.1, 11.1, 11.2_
  - [~] 6.8 Migrar `connectivity`, `ble` y `nfc`
    - `connectivity` desde `network_service`, `real_network_service` y `demos/network/**`; `ble` desde `lib/data/connectivity/real_ble_service.dart`; `nfc` con su servicio, bloc y vista
    - Declarar permisos compartidos (por ejemplo `ACCESS_FINE_LOCATION` en `ble`) en el fragmento propio de cada feature
    - Manifiestos, teoría, README, pruebas colocadas y catálogo
    - _Requirements: 1.2, 7.12, 5.2, 8.1, 11.1, 11.2_
  - [~] 6.9 Migrar `camera`, `audio` y `biometrics`
    - `audio` incluye `audio_*_service`, `real_audio_*`, `audio_temp_files` y `dataDeleter`; `biometrics` incluye `biometric_error_mapper`
    - Manifiestos con permisos de runtime mapeados a `permission_handler`, teoría, plataforma, README, pruebas colocadas y catálogo
    - Confirmar que los 21 features están en `migratedFeatures` y que el catálogo conserva el orden original del menú
    - _Requirements: 1.1, 5.6, 6.2, 7.4, 8.1, 11.1, 11.2_

- [~] 7. Checkpoint - Todos los features migrados
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 8. Herramientas de sincronización y portabilidad
  - [~] 8.1 Implementar el núcleo puro de sincronización
    - Crear `tool/src/platform_sync.dart` con `Fragment`, `SyncResult`, `renderManagedBlock`, `applyBlock`, `checkBlock` y marcadores `BEGIN/END feature-declarations (managed)`
    - Deduplicar por entrada normalizada; claves iOS por nombre con error de conflicto si el texto difiere; orden estable
    - Fallar sin escribir ante marcadores duplicados o desordenados
    - _Requirements: 7.5, 7.6, 7.7, 7.8, 7.9, 7.12_
  - [~] 8.2 Escribir property test de unión sin duplicados
    - **Property 9: La sincronización produce la unión sin duplicados**
    - Crear `test/tool/platform_sync_properties_test.dart` con generadores `Any.fragmentSet` y `Any.managedFile`
    - **Validates: Requirements 7.7, 7.12**
  - [~] 8.3 Escribir property test de `--check`
    - **Property 10: `--check` informa exactamente las diferencias**
    - **Validates: Requirements 7.5, 7.6**
  - [~] 8.4 Escribir property test de texto fuera del bloque
    - **Property 11: La sincronización no toca texto fuera del bloque gestionado**
    - **Validates: Requirements 7.8**
  - [~] 8.5 Escribir property test de idempotencia
    - **Property 12: La sincronización es idempotente**
    - **Validates: Requirements 7.9**
  - [~] 8.6 Crear el script `tool/sync_platform_declarations.dart`
    - Leer `lib/app/features_catalog.dart` por expresión regular para obtener los `featureId`, y leer los fragmentos de `platform/`
    - Modo escritura: insertar los marcadores si faltan (antes de `</manifest>` o `</dict>`), regenerar el bloque en `AndroidManifest.xml` e `Info.plist` y escribir solo si el contenido cambia
    - Modo `--check`: salir con código distinto de cero por entradas faltantes o sobrantes, bloque ausente y diferencias entre `platform/native/*` y los archivos de `android/` e `ios/` según la tabla de `platform/README.md`
    - Ejecutar la herramienta y confirmar que el conjunto de permisos, features y claves es igual al previo a la migración; confirmar que `platform_config_test.dart` pasa
    - _Requirements: 7.5, 7.6, 7.7, 7.8, 7.9, 7.10, 7.11, 15.3_
  - [~] 8.7 Crear `tool/check_feature_portability.dart`
    - Función pura `portabilitySet(featureId, files)` (kernel, feature, `pubspec.yaml` filtrado, `analysis_options.yaml`)
    - Crear el proyecto temporal con catálogo de un solo manifiesto y `main.dart` mínimo; ejecutar `flutter pub get`, `flutter analyze` y `flutter test lib/features/<id>/test`; imprimir salida fallida y salir con código distinto de cero; borrar el directorio en `finally`
    - Sin argumentos, repetir para cada feature del catálogo
    - Ejecutar para `accelerometer` y `gps` y corregir cualquier dependencia lateral encontrada
    - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5, 13.7, 11.6_
  - [~] 8.8 Actualizar el CI
    - Editar `.github/workflows/ci.yml` para ejecutar `flutter analyze`, `flutter test test lib/features`, `dart run tool/sync_platform_declarations.dart --check` y la portabilidad de `accelerometer` y `gps`
    - _Requirements: 11.5, 13.6, 7.5_

- [ ] 9. Documentación
  - [~] 9.1 Documentación del kernel, de features y plantilla
    - Completar `lib/shared/README.md` (APIs públicas permitidas y regla de adición) y `lib/features/README.md` (estructura, plantilla, reglas de import, pasos para añadir, quitar y mover)
    - Completar `lib/features/_template/` con README plantilla, manifiesto de ejemplo y pruebas de ejemplo
    - Confirmar que `checkDocs` pasa para los 21 READMEs
    - _Requirements: 3.5, 8.1, 8.5, 17.1_
  - [~] 9.2 Escribir `docs/feature-first-guide.md`
    - En español: pasos para crear, registrar, quitar y mover un feature, e inclusión de la tabla de rutas legadas a nuevas de todos los archivos migrados
    - _Requirements: 17.2, 17.3_
  - [~] 9.3 Enlazar desde el `README.md` raíz
    - Describir la estructura feature-first y enlazar a `docs/feature-first-guide.md`
    - _Requirements: 17.4_
  - [~] 9.4 Actualizar specs relacionadas
    - Añadir nota de cambio de rutas apuntando a esta spec en `native-hardware-showcase-app`, `hardware-real-only-refactor` e `interactive-hardware-demos`
    - Actualizar `interactive-hardware-demos/tasks.md` con las nuevas rutas de acelerómetro, GPS y luz
    - _Requirements: 10.8, 10.11_

- [ ] 10. Limpieza final
  - [~] 10.1 Eliminar el código legado
    - Eliminar `lib/data/`, `lib/domain/`, `lib/presentation/` (salvo directorios explícitamente conservados para el kernel), `hardware_registry.dart` legado, `support_matrix.dart` sensor-specific, `demo_pages.dart`, `demo_data_deleters.dart` y `theory_content.dart`
    - Retirar el fallback legado de `FeatureRegistry`, router y páginas
    - _Requirements: 6.8, 10.7, 4.4_
  - [~] 10.2 Activar la regla final de guardas y actualizar pruebas globales
    - Poner `legacyRemoved: true` en la política (regla R4.4) y que `migratedFeatures` sea los 21 features
    - Convertir `hardware_registry_test` en prueba de `FeatureRegistry` con la misma semántica de 500 ms; hacer que `startup_isolation_test` registre los 21 manifiestos reales y compruebe que no hay llamadas a plugins; mantener las pruebas de `demo_lifecycle` y `lifecycle_coordinator`
    - _Requirements: 4.4, 6.9, 12.11, 16.3, 16.4, 16.5, 9.6_
  - [~] 10.3 Verificar equivalencia con la línea base
    - Hacer que `behavior_baseline_test.dart` compare `behavior_baseline.json` con el estado generado desde el registro y el catálogo (tarjetas, rutas, matriz 21×6, temas de teoría)
    - Comparar el conjunto de tipos registrados tras `register()` con el de `HardwareRegistry._registerAll` previo y el conteo de pruebas con la línea base
    - _Requirements: 5.3, 5.4, 5.5, 8.6, 9.1, 9.2, 9.3, 10.2, 10.10_

- [~] 11. Checkpoint final - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Las sub-tareas marcadas con `*` son opcionales (pruebas de propiedades) y pueden omitirse para un MVP más rápido.
- Las pruebas de ejemplo y de arquitectura sobre el repositorio real no son opcionales: forman parte de las tareas de implementación.
- Cada propiedad (1 a 14) tiene su propia sub-tarea con la anotación del número de propiedad y los requisitos que valida.
- Los números de sub-tarea 2.4 y 2.2 se ordenan por dependencia en el grafo, no por numeración.
- Cada tarea de migración deja la app compilando y con las pruebas en verde (Req. 10.4).

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1"] },
    { "id": 1, "tasks": ["1.2", "2.1", "2.4"] },
    { "id": 2, "tasks": ["1.3", "2.2", "2.5", "2.7"] },
    { "id": 3, "tasks": ["1.4", "2.3", "2.6", "2.8"] },
    { "id": 4, "tasks": ["1.5", "1.6"] },
    { "id": 5, "tasks": ["2.9", "1.7"] },
    { "id": 6, "tasks": ["1.8"] },
    { "id": 7, "tasks": ["1.9"] },
    { "id": 8, "tasks": ["4.1"] },
    { "id": 9, "tasks": ["4.2"] },
    { "id": 10, "tasks": ["4.3"] },
    { "id": 11, "tasks": ["4.4"] },
    { "id": 12, "tasks": ["6.1"] },
    { "id": 13, "tasks": ["6.2"] },
    { "id": 14, "tasks": ["6.3"] },
    { "id": 15, "tasks": ["6.4"] },
    { "id": 16, "tasks": ["6.5"] },
    { "id": 17, "tasks": ["6.6"] },
    { "id": 18, "tasks": ["6.7"] },
    { "id": 19, "tasks": ["6.8"] },
    { "id": 20, "tasks": ["6.9"] },
    { "id": 21, "tasks": ["8.1"] },
    { "id": 22, "tasks": ["8.2", "8.6"] },
    { "id": 23, "tasks": ["8.3", "8.7"] },
    { "id": 24, "tasks": ["8.4", "8.8"] },
    { "id": 25, "tasks": ["8.5", "9.1", "9.3"] },
    { "id": 26, "tasks": ["9.2", "9.4"] },
    { "id": 27, "tasks": ["10.1"] },
    { "id": 28, "tasks": ["10.2"] },
    { "id": 29, "tasks": ["10.3"] }
  ]
}
```
