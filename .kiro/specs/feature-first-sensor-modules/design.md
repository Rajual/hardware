# Design Document: feature-first-sensor-modules

## Overview

La aplicación Flutter `hardware` está organizada por capas técnicas (`lib/app`, `lib/core`, `lib/data`, `lib/domain`, `lib/presentation`). El código de un sensor está repartido en al menos cinco carpetas y se conecta mediante tres puntos centrales con `switch` o listas globales:

- `lib/core/di/hardware_registry.dart` registra 22 servicios `Real*` en `get_it`.
- `lib/core/platform/support_matrix.dart` contiene la matriz 21×6 de disponibilidad.
- `lib/app/demo_pages.dart` contiene un `switch` sobre `ComponentId` que arma cada demo con su Bloc/Cubit.

Además, `lib/app/demo_data_deleters.dart`, `lib/presentation/theory/theory_content.dart`, `lib/data/permissions/permission_mapping.dart` y los manifiestos nativos mantienen datos por sensor en archivos globales.

Este diseño convierte cada uno de los 21 valores de `ComponentId` en un módulo vertical `lib/features/<feature_id>/` que expone un único `FeatureManifest`. Un archivo `lib/app/features_catalog.dart` lista los manifiestos y un `FeatureRegistry` construye menú, rutas, DI, disponibilidad, teoría y página de permisos de depuración a partir de esa lista. Mover un sensor consiste en copiar su carpeta y añadir una línea al catálogo.

La arquitectura elegida es la **Candidata A: carpetas verticales + catálogo de manifiestos** (ver `architecture_selection.md`). El aislamiento entre features se hace cumplir con pruebas de arquitectura, no con el compilador, para no introducir 22 `pubspec.yaml` ni romper la regla de no tocar dependencias.

### Decisiones de diseño y su justificación

| Decisión | Motivo |
|----------|--------|
| Un `FeatureManifest` por feature, lista única en el catálogo | El orden de la lista es la única fuente de verdad del menú. Añadir o quitar un sensor edita una línea. |
| Aislamiento por pruebas de arquitectura con un verificador de imports puro | Es la única opción compatible con "sin cambios en `pubspec.yaml`" y con pruebas colocadas en `lib/features/<id>/test/`. El verificador es una función pura y se prueba con propiedades. |
| Herramientas de sincronización y portabilidad como scripts Dart en `tool/` con núcleo puro | La lógica (unión, deduplicación, diferencias) se prueba sin tocar el disco; el script solo hace E/S. |
| `FeatureManifest` vive en `lib/shared/feature/` y no depende de `get_it` concreto en la UI | Las vistas no llaman a `GetIt` (Req. 9.5). Solo `buildDemo` y `registerDependencies` reciben el localizador. |
| Los servicios usados por varios features se promueven al kernel antes del segundo uso | Mantiene el grafo en estrella: features → kernel. |
| Migración incremental con un feature piloto (`accelerometer`) | Cada paso deja la app compilando y con las pruebas en verde (Req. 10.4). |
| Snapshot de comportamiento base antes del primer movimiento | Permite comprobar tarjetas, rutas, disponibilidad y temas de teoría tras la migración (Req. 10.10). |

### Hallazgos del código actual que condicionan el diseño

- `ComponentId` usa `lowerCamelCase` (`lightSensor`, `multiTouch`, `inputPeripherals`, `platformChannels`, `platformViews`). El `Feature_Id` es su `snake_case` (`light_sensor`, `multi_touch`, ...). La ruta de demo actual es `/demo/${id.name}` (por ejemplo `/demo/lightSensor`) y **debe conservarse** (Req. 9.2). El `featureId` y la ruta son por tanto dos cosas distintas.
- Algunos directorios de demo actuales no coinciden con el id: `light/` → `light_sensor`, `multitouch/` → `multi_touch`, `network/` → `connectivity`, `ble` usa `lib/data/connectivity/real_ble_service.dart`.
- `ComponentId` vive en `lib/domain/entities/component_id.dart` y lo usan el kernel y la app. Se mueve a `lib/shared/feature/component_id.dart` (es el único lugar permitido para enumerar ids, Req. 3.4).
- `HardwareRegistry` mezcla dos responsabilidades: registro de servicios y seguimiento de suscripciones/disponibilidad. El diseño las separa: el seguimiento y el reinicio en caliente quedan en `FeatureRegistry`; el contenido de `_registerAll` se reparte entre manifiestos.
- `PermissionGateway` es una dependencia de varios features, por lo que se registra en el kernel (`registerKernelDependencies`), no en un feature.
- `IpLocationService` pertenece a `gps` y `NativeTickerChannel`, `DeviceInfoChannel` a `platform_channels`; `FibonacciService` a `ffi`.
- Hay un tipo de plugin compartido: `sensor_stream_adapter.dart` (`sensors_plus`) lo usan acelerómetro, giroscopio, magnetómetro y barómetro. Como lo usan al menos dos features, se promueve al kernel; pero el kernel solo puede importar plugins si se declara como permitido. Ver "Excepción de plugins en el kernel" más abajo.
- `test/support/mocks/*` contiene dobles por sensor. Los de un único feature se mudan a `lib/features/<id>/test/support/`. `mock_permission_gateway.dart` se queda en `test/support/shared/`.

### Alcance

Dentro: estructura de carpetas, kernel compartido, `FeatureManifest`, `FeatureRegistry`, catálogo, herramientas de sincronización de plataforma y de portabilidad, pruebas de arquitectura, plantilla, guía y migración.
Fuera: nuevas funcionalidades, cambios visuales, cambios de versiones en `pubspec.yaml`.

## Architecture

### Vista de componentes

```mermaid
graph TD
    Main[lib/main.dart] --> App[lib/app: App, Router, FeatureRegistry]
    App --> Catalog[lib/app/features_catalog.dart]
    Catalog -->|importa manifiestos| F1[features/accelerometer]
    Catalog --> F2[features/gps]
    Catalog --> Fn[features/... x21]
    App --> Kernel[Shared Kernel: lib/core + lib/shared]
    F1 --> Kernel
    F2 --> Kernel
    Fn --> Kernel
    Guards[test/architecture: ArchitectureGuards] -.lee imports.-> F1
    Guards -.lee.-> Kernel
    Guards -.lee.-> Catalog
    Sync[tool/sync_platform_declarations.dart] -.fragmentos.-> F2
    Sync -.lee lista.-> Catalog
    Port[tool/check_feature_portability.dart] -.copia.-> F1
    Port -.copia.-> Kernel
```

El grafo de imports es una estrella: los features solo apuntan al kernel; el catálogo es la única arista de `lib/app` hacia los features.

### Componentes

| Componente | Ubicación | Estado que posee | Responsabilidad |
|------------|-----------|------------------|-----------------|
| Feature (×21) | `lib/features/<feature_id>/` | Entidades y reglas de dominio, servicio y adaptadores, Bloc/Cubit, datos locales, fragmentos de plataforma, docs, teoría, pruebas | Todo lo relativo a un sensor; expone `FeatureManifest` |
| SharedKernel | `lib/core/`, `lib/shared/` | Tipos `Availability`, `HardwareFailure`, `PermissionState`, flujo de permisos, ciclo de vida, `DemoScaffold`, kit de aprendizaje, tipo `FeatureManifest` | Código usado por 2 o más features; nunca importa features |
| FeaturesCatalog | `lib/app/features_catalog.dart` | Lista ordenada de manifiestos | Único archivo fuera de `lib/features/` que importa features |
| FeatureRegistry | `lib/app/feature_registry.dart` | Registros de GetIt, suscripciones seguidas, disponibilidad vigente | Valida duplicados; construye menú, rutas, DI, teoría, permisos; sin acceso a hardware al arrancar |
| ArchitectureGuards | `test/architecture/` | Grafo de imports (solo lectura) | Aislamiento, estructura, documentación y reglas de `pubspec` |
| PlatformSyncTool | `tool/sync_platform_declarations.dart` | Bloques gestionados en `AndroidManifest.xml` e `Info.plist` | Generar y verificar declaraciones; idempotente |
| PortabilityTool | `tool/check_feature_portability.dart` | Proyecto temporal | Demostrar que un feature + kernel compilan y pasan sus pruebas solos |

### Flujo de información

```mermaid
sequenceDiagram
    participant Main as main.dart
    participant Reg as FeatureRegistry
    participant Cat as FeaturesCatalog
    participant Kern as SharedKernel
    participant Man as FeatureManifest (x21)
    participant Router as GoRouter
    Main->>Reg: FeatureRegistry(locator, platform, catalog)
    Reg->>Cat: featuresCatalog (lista ordenada)
    Reg->>Reg: validar ids y featureIds únicos
    Reg->>Kern: registerKernelDependencies(locator)
    loop por manifiesto
        Reg->>Man: registerDependencies(locator, registry)
        Note over Man,Reg: solo registerLazySingleton, sin llamadas a plugins
    end
    Main->>Router: buildRouter(registry)
    Router->>Reg: manifests, availabilityOf(id), theoryTopics
    Router->>Man: buildDemo(context, locator) al abrir /demo/<id.name>
```

Dirección de dependencias permitida, por capa dentro de un feature:

```mermaid
graph LR
    P[presentation] --> D[domain]
    Da[data] --> D
    M[feature manifest] --> P
    M --> Da
    M --> D
    P --> K[SharedKernel]
    Da --> K
    D --> KD[SharedKernel domain types]
```

### Estructura de carpetas

```
lib/
  main.dart
  app/
    app.dart
    app_router.dart
    features_catalog.dart        # único import de features
    feature_registry.dart
  core/                          # kernel: infraestructura
    di/ lifecycle/ logging/ rate/ platform/ theme/
  shared/                        # kernel: tipos y UI genéricos
    README.md
    feature/                     # FeatureManifest, ComponentId, PermissionRequirement
    domain/                      # Availability, HardwareFailure, PermissionState, Result, TheoryTopic
    permissions/                 # PermissionGateway, real, PermissionFlowBloc/Gate, diálogo
    learning/                    # kit genérico (InteractiveDemoTemplate, LiveChart, ...)
    sensor_stream/               # SensorStreamBloc, sensor_demo_widgets, sensor_stream_adapter
    widgets/                     # DemoScaffold, DemoLifecycle, FocusRing
    home/ theory/ debug_permissions/
  features/
    README.md
    _template/
    accelerometer/
      accelerometer_feature.dart # FeatureManifest
      README.md
      domain/    # accelerometer_service.dart, accel_sample.dart, tilt_rules.dart, peak_rules.dart
      data/      # real_accelerometer_service.dart
      presentation/  # bloc/, view/, widgets/ (bubble_level, indicador_acelerometro)
      platform/  # android_permissions.xml.fragment, ios_info_plist.fragment, pubspec_dependencies.yaml, README.md
      theory/    # accelerometer_theory.dart
      test/      # domain/, data/, presentation/, support/
    gps/ ... (igual)
tool/
  sync_platform_declarations.dart
  check_feature_portability.dart
  src/                           # núcleo puro, probado con propiedades
test/
  architecture/                  # guardas
  support/shared/                # dobles de uso compartido
```

El directorio `theory/` es una incorporación al contenido de la Requirement 1.3: contiene `Feature_Theory` (Req. 8.6). La Requirement 1.3 exige como mínimo `domain/`, `data/`, `presentation/`, `platform/`, `test/`; un directorio adicional `theory/` no la contradice y la prueba de estructura lo exige también.

### Mapeo de identificadores

| `ComponentId` | `featureId` / carpeta | Ruta (sin cambios) |
|---------------|-----------------------|--------------------|
| camera | `camera` | `/demo/camera` |
| biometrics | `biometrics` | `/demo/biometrics` |
| gps | `gps` | `/demo/gps` |
| accelerometer | `accelerometer` | `/demo/accelerometer` |
| gyroscope | `gyroscope` | `/demo/gyroscope` |
| magnetometer | `magnetometer` | `/demo/magnetometer` |
| barometer | `barometer` | `/demo/barometer` |
| connectivity | `connectivity` | `/demo/connectivity` |
| ble | `ble` | `/demo/ble` |
| nfc | `nfc` | `/demo/nfc` |
| audio | `audio` | `/demo/audio` |
| haptics | `haptics` | `/demo/haptics` |
| lightSensor | `light_sensor` | `/demo/lightSensor` |
| proximity | `proximity` | `/demo/proximity` |
| multiTouch | `multi_touch` | `/demo/multiTouch` |
| battery | `battery` | `/demo/battery` |
| storage | `storage` | `/demo/storage` |
| inputPeripherals | `input_peripherals` | `/demo/inputPeripherals` |
| platformChannels | `platform_channels` | `/demo/platformChannels` |
| ffi | `ffi` | `/demo/ffi` |
| platformViews | `platform_views` | `/demo/platformViews` |

La conversión `ComponentId.name` → `featureId` es una función pura (`featureIdOf`) que inserta `_` antes de cada mayúscula y pasa a minúsculas. La prueba de arquitectura la usa para el Req. 1.2.

### Excepción de plugins en el kernel

El Req. 2.7 limita los plugins de hardware a `data/` de cada feature, y el Req. 3.2 pone `RealPermissionGateway` (que usa `permission_handler`) en el kernel. Por eso el verificador acepta dos zonas para plugins: `lib/features/*/data/` y una lista explícita de archivos del kernel (`kernelPluginAllowlist`): `lib/shared/permissions/real_permission_gateway.dart`, `lib/shared/permissions/permission_mapping.dart`, `lib/shared/sensor_stream/sensor_stream_adapter.dart`. Añadir un archivo a esa lista exige editar el verificador, lo que queda visible en revisión.

## Components and Interfaces

### FeatureManifest (kernel)

```dart
// lib/shared/feature/feature_manifest.dart
typedef DependencyRegistrar = void Function(
  GetIt locator,
  FeatureRegistrationContext context,
);
typedef DemoBuilder = Widget Function(BuildContext context, GetIt locator);
typedef DataDeleter = Future<DeletionReport> Function(GetIt locator);

@immutable
class FeatureManifest {
  const FeatureManifest({
    required this.id,
    required this.featureId,
    required this.card,
    required this.availability,
    required this.registerDependencies,
    required this.buildDemo,
    this.theoryTopics = const [],
    this.permissions = const [],
    this.dataDeleter,
  });

  final ComponentId id;
  final String featureId;
  final FeatureCard card;                         // title, subtitle, icon, category
  final Map<AppPlatform, Availability> availability;
  final DependencyRegistrar registerDependencies;
  final DemoBuilder buildDemo;
  final List<TheoryTopic> theoryTopics;
  final List<PermissionRequirement> permissions;
  final DataDeleter? dataDeleter;
}

@immutable
class FeatureCard {
  const FeatureCard({required this.title, required this.subtitle,
      required this.icon, required this.category});
  // ...
}

@immutable
class PermissionRequirement {
  const PermissionRequirement({required this.label, required this.permission,
      this.platforms = AppPlatform.values});
  final String label;
  final Permission permission;          // mapeo existente de permission_mapping.dart
  final Set<AppPlatform> platforms;
}

/// Lo único que un manifiesto puede usar del registro al registrar sus servicios.
abstract interface class FeatureRegistrationContext {
  T track<T extends StreamSubscription<dynamic>>(T subscription);
  void untrack(StreamSubscription<dynamic> subscription);
  void addLazy<T extends Object>(T Function() factory);   // registra y recuerda la baja
}
```

`FeatureCard` toma sus valores de `lib/domain/entities/hardware_card_model.dart` y `lib/presentation/home/home_strings.dart`. El diseño conserva títulos, subtítulos e íconos tal cual (Req. 9.1).

`registerDependencies` usa `context.addLazy` en lugar de `GetIt.registerLazySingleton` directo, de modo que `unregisterAll` pueda deshacer todo, como hacía `HardwareRegistry._add`.

Ejemplo de manifiesto del piloto:

```dart
// lib/features/accelerometer/accelerometer_feature.dart
const accelerometerFeature = FeatureManifest(
  id: ComponentId.accelerometer,
  featureId: 'accelerometer',
  card: FeatureCard(/* igual que hoy */),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.unsupported,
    AppPlatform.macos: Availability.unsupported,
    AppPlatform.windows: Availability.unsupported,
    AppPlatform.linux: Availability.unsupported,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: accelerometerTheory,
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext c) =>
    c.addLazy<AccelerometerService>(RealAccelerometerService.new);

Widget _buildDemo(BuildContext context, GetIt locator) =>
    BlocProvider<AccelerometerBloc>(
      create: (_) => AccelerometerBloc(/* igual que hoy */)..add(const AccelerometerStarted()),
      child: AccelerometerView(/* ... */),
    );
```

Como `registerDependencies` y `buildDemo` son funciones de nivel superior, la constante es `const`-construible (Req. 5.7).

### FeatureRegistry (app)

```dart
class FeatureRegistry implements FeatureRegistrationContext {
  FeatureRegistry({
    required GetIt locator,
    required List<FeatureManifest> manifests,
    AppPlatform? platform,
    Map<ComponentId, Availability>? availability,
  });

  final AppPlatform platform;
  List<FeatureManifest> get manifests;                 // orden del catálogo
  FeatureManifest? manifestOf(ComponentId id);
  Availability availabilityOf(ComponentId id);         // unsupported si no hay manifiesto
  List<TheoryTopic> get theoryTopics;                  // concatenación en orden del catálogo
  List<PermissionRequirement> get permissions;         // unión en orden del catálogo
  bool get isRegistered;

  void register({Map<ComponentId, Availability>? availability});
  void unregisterAll();
  Future<void> updateAvailability(Map<ComponentId, Availability> availability);
  Future<void> cancelSubscriptions();                  // 500 ms por suscripción
  Future<void> dispose();
}
```

Comportamiento:

- El constructor valida duplicados: si dos manifiestos comparten `id` o `featureId`, lanza `DuplicateFeatureError(identifier)` cuyo mensaje contiene el identificador duplicado (Req. 6.6).
- `register` llama a `registerKernelDependencies`, luego a `registerDependencies` de cada manifiesto en orden. Solo se llama a `locator.registerLazySingleton`; ningún factory se ejecuta (Req. 6.3, 16.1, 16.2).
- `availabilityOf(id)` busca primero el mapa de disponibilidad resuelta, luego `manifest.availability[platform]`, y devuelve `Availability.unsupported` si no hay manifiesto (Req. 6.7).
- Se conservan `track`, `untrack`, `cancelSubscriptions` con `kSubscriptionCancelTimeout = 500 ms` y `updateAvailability` con re-registro en caliente (Req. 6.9).
- Compatibilidad durante la migración: `FeatureRegistry` se crea sobre `HardwareRegistry` actual como fachada y absorbe `_registerAll` por partes. Mientras existan servicios sin migrar, el registro legado sigue registrando los de los features pendientes (ver "Estrategia de migración").

### Catálogo

```dart
// lib/app/features_catalog.dart  (único archivo fuera de features que importa features)
import '../features/camera/camera_feature.dart';
// ... 21 imports
final List<FeatureManifest> featuresCatalog = <FeatureManifest>[
  cameraFeature,
  biometricsFeature,
  // mismo orden que el menú actual
];
```

El orden actual del menú es el orden de `ComponentId.values`, que coincide con el del enum y se transcribe tal cual.

### Router y páginas dirigidas por manifiesto

- `buildRouter(registry)` reemplaza `for (final id in ComponentId.values)` por `for (final m in registry.manifests)` con `GoRoute(path: demoPath(m.id), builder: (c, s) => m.buildDemo(c, locator))`.
- Una ruta comodín `/demo/:id` registrada después de las específicas devuelve `FeatureUnavailablePage` cuando no hay manifiesto (Req. 6.7). La página no lanza excepciones.
- `demoPath(id)` se mueve a `lib/app/routes.dart` y sigue devolviendo `/demo/${id.name}` (Req. 9.2).
- `theoryPath(id)` conserva `/theory?topic=<topic_id>`. El mapa `topicForDemo` se reemplaza por una búsqueda en `registry.theoryTopics` por `relatedDemo` (Req. 8.8, 9.3).
- `TheoryPage` recibe `topics` del registro en lugar de leer `theory_content.dart`.
- `HomePage`/`HomeBloc` reciben las tarjetas de `registry.manifests` (Req. 9.1) en lugar de la lista fija de `card_rules.dart`.
- `PermissionsDebugPage` lee `registry.permissions` (Req. 9.7).
- `demo_data_deleters.dart` se reemplaza por un recorrido de `manifest.dataDeleter` (Req. 5.6).

### Núcleo puro de las guardas de arquitectura

El verificador es una función pura sobre una representación en memoria del repositorio, de modo que se prueba con árboles sintéticos (Req. 12.12). La prueba real lo alimenta con el árbol de `lib/` y `test/`.

```dart
// test/architecture/support/import_checker.dart
enum ZoneKind { kernel, featureDomain, featureData, featurePresentation,
                featureManifest, featureTest, featureOther, catalog, app,
                legacy, testOutside, testArchitecture, testSupportShared }

class SourceFile {
  const SourceFile(this.path, this.imports);   // path normalizado desde la raíz del repo
  final String path;
  final List<String> imports;                  // URIs de import y export tal como se escriben
}

class Violation {
  const Violation({required this.file, required this.uri, required this.rule});
  final String file;
  final String uri;
  final String rule;                           // identificador de regla, p. ej. 'R4.1'
}

class ImportPolicy {
  const ImportPolicy({required this.featureIds,
      required this.pluginPackages, required this.kernelPluginAllowlist});
  // ...
}

String? resolveImport(String fromPath, String uri);          // a ruta normalizada o null si es package externo
ZoneKind zoneOf(String path, ImportPolicy policy);
List<Violation> checkImports(List<SourceFile> files, ImportPolicy policy);
String describe(Violation v);                                // "file: <path>\nimport: <uri>\nrule: <rule>"
```

`resolveImport` resuelve rutas relativas (`../../x.dart`), URIs `package:hardware/...` y `package:<otro>/...`. Las directivas `export` se extraen con la misma expresión regular que usa `import_rules_test.dart` hoy y se tratan como imports (Req. 12.10).

Reglas de `checkImports` (cada regla tiene un identificador citado en los mensajes):

| Regla | Descripción | Req. |
|-------|-------------|------|
| R2.6 | `features/*/domain/` solo importa Dart core (sin `dart:ui`, `dart:io`), paquetes aprobados para dominio (`meta`, `equatable`, `fpdart` si están en `pubspec.yaml`), dominio del kernel y archivos del mismo feature en `domain/` | 2.6, 12.4 |
| R2.7 | Solo `features/*/data/` y `kernelPluginAllowlist` importan plugins de hardware | 2.7, 12.5 |
| R2.5 | Dentro de un feature, `domain` no importa `data`/`presentation` y `data` no importa `presentation` | 2.5 |
| R3.3 | `lib/core` y `lib/shared` no importan `lib/features` | 3.3, 12.2 |
| R4.1 | Un feature no importa otro feature | 4.1, 12.1 |
| R4.2 | Un feature solo importa kernel, Flutter, Dart, paquetes de `pubspec.yaml` y su propia carpeta | 4.2 |
| R4.3 | Un feature no importa `lib/app/` | 4.3 |
| R4.4 | Un feature no importa `lib/data`, `lib/domain` ni `lib/presentation` legados (activa cuando se eliminan, ver flag `legacyRemoved`) | 4.4 |
| R6.1 | Fuera de `lib/features/`, solo `features_catalog.dart` y pruebas importan `lib/features/` | 6.1, 12.3 |
| R9.5 | `get_it` solo se importa desde el archivo de manifiesto del feature y desde `data/` | 9.5 |
| R11.7 | Ningún archivo que no sea de prueba importa `lib/features/*/test/` | 11.7 |
| R11.8 | Una prueba de `test/` fuera de `architecture/`, `support/shared/` y el espejo del kernel solo importa el manifiesto de un feature | 11.8 |
| R4.6 | Pruebas de feature importan lo permitido para el feature más `flutter_test`, `bloc_test`, `mocktail`, `glados` y su carpeta `test/support/` o `test/support/shared/` | 4.6 |

Otras comprobaciones de arquitectura, que no son de imports, también son funciones puras:

```dart
Set<String> folderDiff({...})            // featureIdOf(ComponentId.values) vs carpetas (excluye `_template`)
List<StructureViolation> checkStructure(Set<String> existingPaths, List<String> featureIds);
List<DocViolation> checkDocs(String readme, DocFacts derived);   // secciones, paquetes, archivos del kernel
List<PubspecViolation> checkPubspecDeps(Set<String> importedPackages,
    Map<String,String> featureDeps, Map<String,String> rootDeps);
List<NativeDrift> checkNativeReferences(Map<String,String> refs);
```

### PlatformSyncTool

```dart
// tool/src/platform_sync.dart (puro)
class Fragment { final String featureId; final Set<String> androidEntries; final Set<String> iosEntries; }
class SyncResult { final String androidXml; final String infoPlist; }

String renderManagedBlock(Iterable<Set<String>> perFeatureEntries, BlockStyle style);   // unión, sin duplicados, orden estable
String applyBlock(String fileContent, String block, BlockMarkers markers);              // reemplaza solo el bloque gestionado
CheckReport checkBlock(String fileContent, Set<String> expected, BlockMarkers markers); // faltantes y sobrantes
```

- Los bloques gestionados se delimitan con marcadores: `<!-- BEGIN feature-declarations (managed) -->` / `<!-- END ... -->` en `AndroidManifest.xml` y los mismos comentarios XML en `Info.plist`.
- Cada entrada es una línea normalizada (por ejemplo `<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>` o el par `<key>NSCameraUsageDescription</key><string>...</string>` en una sola unidad). La normalización recorta espacios y descarta duplicados exactos. Las claves de iOS se deduplican por nombre de clave, de modo que dos fragmentos con la misma clave y distinto texto producen un error de conflicto en lugar de elegir uno al azar.
- Modo normal: lee los fragmentos de los features registrados (la herramienta importa `featuresCatalog` por `featureId` leyendo el archivo del catálogo con una expresión regular, sin ejecutar Flutter), calcula la unión y reescribe cada archivo solo si el contenido cambia.
- Modo `--check`: sale con código distinto de cero si falta una entrada declarada, y lista las entradas del bloque que ningún feature declara. No escribe archivos.
- Compara también `platform/native/*` con los archivos de `android/` e `ios/` que documentan, según una tabla en `platform/README.md` (Req. 15.3).

### PortabilityTool

`tool/check_feature_portability.dart <feature_id>`:

1. Calcula el conjunto de archivos a copiar: `lib/core`, `lib/shared`, `lib/features/<id>/`, `pubspec.yaml` filtrado, `analysis_options.yaml`. La función `portabilitySet(featureId, files)` es pura y devuelve las rutas.
2. Crea un proyecto temporal con un `features_catalog.dart` de un solo manifiesto y un `main.dart` mínimo.
3. Ejecuta `flutter pub get`, `flutter analyze` y `flutter test lib/features/<id>/test`.
4. Imprime la salida de los pasos fallidos y sale con código distinto de cero si alguno falla.
5. Borra el proyecto temporal en un bloque `finally`.
6. Sin argumentos, repite el proceso para cada feature del catálogo.

### Integración con CI

`.github/workflows/ci.yml` pasa a ejecutar, además de `flutter analyze` y `flutter test`, los comandos:

```
flutter test test lib/features
dart run tool/sync_platform_declarations.dart --check
dart run tool/check_feature_portability.dart accelerometer
dart run tool/check_feature_portability.dart gps
```

`flutter test lib/features` ejecuta las pruebas colocadas en `lib/features/*/test/` (`flutter test` acepta varios directorios).

### Exclusión de pruebas colocadas del build de release

Flutter solo compila lo alcanzable desde `main.dart`, de modo que los archivos en `lib/features/*/test/` no entran en el binario mientras ningún código de producción los importe. La regla R11.7 garantiza esa condición. Los archivos `*_test.dart` dentro de `lib/` no se publican como assets.

## Data Models

### Representación de repositorio para guardas

```dart
class RepoSnapshot {
  final List<SourceFile> dartFiles;      // lib/**, test/**, tool/**
  final Set<String> paths;               // todos los archivos y directorios (incluye .gitkeep)
  final Map<String, String> texts;       // READMEs, pubspec_dependencies.yaml, fragmentos
}
```

### Fragmentos de plataforma

`android_permissions.xml.fragment` (ejemplo `gps`):

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-feature android:name="android.hardware.location.gps" android:required="false"/>
```

`ios_info_plist.fragment` (ejemplo `gps`):

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Necesitamos tu ubicación para mostrar la demo de GPS.</string>
```

Los textos en español se copian literalmente de `ios/Runner/Info.plist` actual. En features sin permisos (por ejemplo `ffi`) los fragmentos están vacíos y `platform/README.md` indica el motivo (Req. 1.4).

### `platform/pubspec_dependencies.yaml`

```yaml
dependencies:
  geolocator: ^14.0.0     # igual que pubspec.yaml raíz
  permission_handler: ^12.0.0
```

Las restricciones se copian del `pubspec.yaml` raíz sin cambiarlas. Las versiones reales las lee el generador inicial del archivo.

### `platform/native/` y tabla de correspondencia

`platform/README.md` contiene una tabla Markdown con columnas `Referencia`, `Fuente de verdad en el proyecto`, `Destino en el proyecto huésped`. La herramienta lee esa tabla para comparar contenidos.

### Instantánea de comportamiento base

Archivo `test/architecture/baseline/behavior_baseline.json`, generado una vez antes del primer movimiento:

```json
{
  "cards": [{"id": "camera", "title": "...", "subtitle": "...", "icon": 57415, "category": "..."}],
  "routes": ["/demo/camera", "..."],
  "availability": {"camera": {"android": "available", "ios": "available"}},
  "theoryTopics": [{"id": "...", "relatedDemo": "...", "textHash": "sha256"}]
}
```

Una prueba compara este archivo con el estado generado desde el registro y el catálogo (Req. 10.10).

### Esqueleto de `README.md` de feature

Secciones obligatorias, en este orden, en español: `Propósito`, `Plataformas soportadas`, `Permisos`, `Dependencias de pubspec.yaml`, `Dependencias del Shared_Kernel`, `Estructura de carpetas`, `Cómo registrar el Feature`, `Cómo mover el Feature a otro proyecto`, `Pruebas`. Las dos secciones de dependencias contienen listas con viñetas de la forma `` - `paquete` `` o `` - `ruta/relativa.dart` ``, para que la guarda las extraiga con una expresión regular.

### Plan de migración de archivos (resumen por feature)

| Feature | Procedencia principal (legado → nuevo) |
|---------|----------------------------------------|
| accelerometer | `domain/services/accelerometer_service.dart`, `domain/entities/accel_sample.dart`, `domain/rules/learning/{tilt,peak}_rules.dart`, `data/sensors/real_accelerometer_service.dart`, `presentation/demos/accelerometer/**`, `presentation/learning/{painters/bubble_level_painter,widgets/bubble_level}.dart`, tests en `test/presentation/demos/accelerometer/`, `test/domain/rules/learning/tilt_and_peak_properties_test.dart`, `test/support/mocks/mock_accelerometer_service.dart` |
| gps | `gps_service.dart`, `ip_location_service.dart`, `geo_position.dart`, `accuracy_level.dart`, `distance_rules.dart`, `trail_rules.dart`, `real_gps_service.dart`, `http_ip_location_service.dart`, `trail_cubit`, `trail_painter`, `trail_view`, `demos/gps/**` |
| light_sensor | `light_sensor_service.dart`, `light_rules.dart`, `real_light_sensor_service.dart`, `level_meter*`, `demos/light/**` |
| gyroscope, magnetometer, barometer | servicio, `Real*`, bloc y vista de cada uno; `SensorStreamBloc`, `sensor_demo_widgets` y `sensor_stream_adapter` quedan en `lib/shared/sensor_stream/` |
| connectivity | `network_service.dart`, `real_network_service.dart`, `demos/network/**` |
| ble, nfc | servicio, `Real*`, bloc, vista |
| audio | `audio_*_service.dart`, `real_audio_*`, `audio_temp_files.dart`, `demos/audio/**` |
| platform_channels | `device_info_channel.dart`, `native_ticker_channel.dart`, `device_info.dart`, Pigeon y `federated_plugins_card.dart` |
| ffi | `fibonacci_*`, `fibonacci_service.dart`, `fibonacci_result.dart`, `demos/ffi/**` |
| platform_views | `native_view.dart`, `platform_views_*` |
| multi_touch | `pointer_state.dart`, `pointer_rules.dart`, `demos/multitouch/**`, `refresh_rate_cubit` |
| input_peripherals, haptics, battery, storage, camera, biometrics | servicio, `Real*`, bloc/cubit, vista, reglas propias (`deletion_report`, `biometric_error_mapper`, etc.) |
| Kernel | `availability`, `component_id`, `hardware_failure`, `permission_state`, `permission_gateway`, `real_permission_gateway`, `permission_mapping`, `permission_flow*`, `dialogo_justificacion`, `lifecycle/*`, `rate/*`, `logging/*`, `theme/*`, `demo_scaffold`, `demo_lifecycle`, `focus_ring`, kit de aprendizaje genérico, `theory_topic`, `theory_page`, `home`, `debug_permissions` |

Archivos que hoy son compartidos y deben analizarse antes de mover (regla de promoción): `lib/domain/rules/decision_rules.dart`, `card_rules.dart`, `layout.dart`, `validators.dart`, `sensor_display.dart`, `environment_display.dart`, `deletion_report.dart`, `learning/chart_mapping.dart`, `learning/failure_rules.dart`, `learning/challenge_catalog.dart`, `learning/interpretation_rules.dart`, `learning/learning_constants.dart`. La regla: si lo usan 2 o más features pasa al kernel; si lo usa uno solo, va a ese feature. `learning/challenge_catalog.dart` y `learning/learning_constants.dart` se revisan archivo a archivo, porque contienen constantes por sensor mezcladas con las genéricas; las constantes por sensor se dividen y se mueven a su feature.

### Estrategia de migración

1. **Base:** generar `behavior_baseline.json`. Ejecutar `flutter analyze` y `flutter test` y anotar el número de pruebas.
2. **Kernel y esqueleto:** crear `lib/shared/`, mover `ComponentId`, `Availability`, etc. con `git mv`; introducir `FeatureManifest`, `FeatureRegistry`, `features_catalog.dart` vacío, `_template`, guardas de arquitectura y herramientas. `FeatureRegistry` convive con `HardwareRegistry` legado: registra primero los manifiestos y luego completa con el registro legado los componentes que aún no tienen manifiesto.
3. **Piloto `accelerometer`:** mover todo, crear manifiesto, fragmentos, README, teoría, pruebas colocadas; eliminar de los archivos centrales las entradas del acelerómetro.
4. **Resto de features** uno por uno, ordenados de menor a mayor acoplamiento: `battery`, `haptics`, `storage`, `ffi`, `platform_views`, `platform_channels`, `multi_touch`, `input_peripherals`, `proximity`, `light_sensor`, `gyroscope`, `magnetometer`, `barometer`, `gps`, `connectivity`, `ble`, `nfc`, `camera`, `audio`, `biometrics`.
5. **Cierre:** eliminar `lib/data`, `lib/domain`, `lib/presentation`, `hardware_registry.dart` legado, `support_matrix.dart`, `demo_pages.dart`, `demo_data_deleters.dart`, `theory_content.dart`; activar `legacyRemoved: true` en la política (regla R4.4); actualizar documentos de specs relacionadas y `interactive-hardware-demos/tasks.md` con las nuevas rutas; escribir `docs/feature-first-guide.md` con la tabla de rutas antiguas y nuevas; enlazar desde `README.md`.

Cada paso usa `git mv` para conservar el historial (Req. 10.3) y debe terminar con `flutter analyze` sin advertencias nuevas y con el mismo número de pruebas o más (Req. 10.1, 10.2). Las guardas se activan por etapas: las reglas de aislamiento entre features y de kernel desde el paso 2; las de estructura completa por feature migrado (una lista `migratedFeatures` controla qué features se exigen); la regla R4.4 al final.

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

Las propiedades se aplican a las funciones puras del diseño: el verificador de imports, el verificador de estructura y documentación, el registro de features y el núcleo de la herramienta de sincronización. Las comprobaciones sobre el repositorio real (ubicación de archivos, snapshot de comportamiento, CI, portabilidad) son pruebas de ejemplo o de integración y se describen en la estrategia de pruebas.

### Property 1: Correspondencia entre `ComponentId` y carpetas de features

*For any* conjunto de valores `ComponentId` y *for any* conjunto de nombres de carpeta bajo `lib/features/` (ignorando `_template`), `folderDiff` informa exactamente los identificadores sin carpeta y exactamente las carpetas sin identificador, y el resultado es vacío si y solo si `{featureIdOf(id)}` es igual al conjunto de carpetas.

**Validates: Requirements 1.1, 1.2, 1.5, 1.6, 17.1**

### Property 2: El verificador de estructura informa exactamente lo que falta

*For any* árbol sintético de features al que se eliminan subconjuntos aleatorios de los elementos requeridos (`domain/`, `data/`, `presentation/`, `platform/`, `test/`, `README.md`, `<feature_id>_feature.dart`, fragmentos de plataforma), y *for any* README al que se eliminan secciones obligatorias aleatorias, `checkStructure` y `checkDocs` informan exactamente el conjunto de elementos y secciones eliminados, y nada más.

**Validates: Requirements 1.3, 1.4, 8.1, 12.6, 12.7, 12.8**

### Property 3: El verificador de imports informa exactamente las violaciones insertadas

*For any* árbol sintético de archivos con un conjunto aleatorio de features, imports legales y un conjunto aleatorio de violaciones insertadas (feature a feature, kernel a feature, `lib/app` desde un feature, dominio con Flutter UI, `dart:ui`, `dart:io` o un plugin, plugin fuera de `data/`, `get_it` en una vista, import de `features/*/test/` desde código de producción, import de internos de feature desde una prueba externa, import de feature fuera del catálogo), con cada import escrito como ruta relativa, como URI `package:hardware/...` o como `export`, `checkImports` informa exactamente el conjunto de violaciones insertadas, cada una con la regla correcta, y ninguna otra.

**Validates: Requirements 2.5, 2.6, 2.7, 3.3, 4.1, 4.2, 4.3, 4.4, 4.6, 6.1, 9.5, 11.7, 11.8, 12.1, 12.2, 12.3, 12.4, 12.5, 12.10, 12.12**

### Property 4: Cada violación se describe con archivo, import y regla

*For any* `Violation`, `describe(violation)` contiene la ruta del archivo, el URI del import tal como se escribió y el identificador de la regla incumplida.

**Validates: Requirements 12.9**

### Property 5: El registro refleja el catálogo en orden y sin añadidos

*For any* lista de manifiestos con identificadores únicos, `FeatureRegistry` expone tarjetas, rutas de demo, temas de teoría, disponibilidad y permisos exactamente en el orden de la lista y solo de los manifiestos presentes; *for any* manifiesto retirado de la lista, sus tarjetas, ruta, temas y permisos desaparecen y el resto permanece sin cambios. La lista de permisos que lee la página de depuración es la concatenación de los permisos de los manifiestos.

**Validates: Requirements 6.2, 6.4, 6.5, 9.1, 9.7**

### Property 6: Los identificadores duplicados hacen fallar el arranque

*For any* lista de manifiestos en la que dos entradas comparten `id` o `featureId`, construir el `FeatureRegistry` falla con `DuplicateFeatureError` y el mensaje de error contiene el identificador duplicado.

**Validates: Requirements 6.6**

### Property 7: Un componente sin manifiesto es `unsupported`

*For any* catálogo y *for any* `ComponentId` sin manifiesto en él, `availabilityOf` devuelve `Availability.unsupported` y `manifestOf` devuelve `null`, sin lanzar excepciones.

**Validates: Requirements 6.7**

### Property 8: El arranque no ejecuta fábricas y el registro es perezoso

*For any* catálogo de manifiestos cuyos registradores crean fábricas con contadores de invocación, tras `register()` ningún contador ha aumentado y no se ha invocado ninguna llamada a plugin ni solicitud de permiso; al resolver un servicio, solo el contador de ese servicio pasa de 0 a 1, y resolverlo de nuevo no lo incrementa.

**Validates: Requirements 6.3, 16.1, 16.2, 16.3**

### Property 9: La sincronización produce la unión sin duplicados

*For any* colección de fragmentos de features (con entradas compartidas entre varios features), el bloque gestionado generado contiene cada entrada única exactamente una vez, contiene todas las entradas de todos los fragmentos y no contiene ninguna otra.

**Validates: Requirements 7.7, 7.12**

### Property 10: `--check` informa exactamente las diferencias

*For any* conjunto esperado de entradas y *for any* bloque gestionado obtenido quitando un subconjunto aleatorio de entradas y añadiendo un subconjunto aleatorio de entradas ajenas, `checkBlock` informa como faltantes exactamente las entradas quitadas y como sobrantes exactamente las añadidas, y el resultado es vacío si y solo si el bloque es igual al esperado.

**Validates: Requirements 7.5, 7.6**

### Property 11: La sincronización no toca texto fuera del bloque gestionado

*For any* contenido de `AndroidManifest.xml` o `Info.plist` con texto arbitrario antes y después del bloque gestionado, `applyBlock` produce un resultado cuyo prefijo anterior a `BEGIN` y cuyo sufijo posterior a `END` son idénticos byte a byte a los originales.

**Validates: Requirements 7.8**

### Property 12: La sincronización es idempotente

*For any* colección de fragmentos y *for any* contenido de archivo con o sin bloque gestionado previo, aplicar la sincronización dos veces seguidas produce el mismo contenido que aplicarla una vez.

**Validates: Requirements 7.9**

### Property 13: Documentación y dependencias coinciden con los imports

*For any* feature sintético con un conjunto aleatorio de paquetes y archivos del kernel importados, un README y un `pubspec_dependencies.yaml` generados a partir de ese conjunto no producen violaciones; *for any* diferencia aleatoria (paquete o archivo del kernel faltante o sobrante en el README, paquete importado y no declarado, restricción distinta de la raíz, paquete del feature ausente de la raíz), `checkDocs` y `checkPubspecDeps` informan exactamente esas diferencias.

**Validates: Requirements 8.2, 8.3, 8.4, 14.2, 14.3, 14.4**

### Property 14: Las referencias nativas se comparan con su fuente

*For any* conjunto de pares (referencia en `platform/native/`, archivo fuente en `android/` o `ios/`) con contenidos aleatorios, `checkNativeReferences` informa exactamente los pares cuyo contenido difiere.

**Validates: Requirements 15.3**

## Error Handling

| Situación | Comportamiento |
|-----------|----------------|
| Manifiestos con `id` o `featureId` duplicado | `FeatureRegistry` lanza `DuplicateFeatureError` con el identificador en el mensaje durante el arranque (falla rápido, Req. 6.6) |
| Ruta `/demo/<x>` sin manifiesto | `FeatureUnavailablePage` con texto en español y botón de volver; no se lanza excepción (Req. 6.7) |
| Manifiesto retirado del catálogo | La app compila (no hay referencias fuera del catálogo, garantizado por R6.1) y no muestra su tarjeta, ruta ni teoría (Req. 6.5) |
| Cancelación de suscripción lenta al reiniciar | Se limita a 500 ms por suscripción y los errores se ignoran, como hoy (Req. 6.9) |
| Servicio no soportado en la plataforma actual | Igual que hoy: la implementación `Real*` devuelve `UnsupportedFailure` tipado; la tarjeta aparece como no disponible según el manifiesto |
| Fragmentos con la misma clave iOS y texto distinto | `sync_platform_declarations` termina con código distinto de cero e informa la clave y los features en conflicto; no elige uno |
| Marcadores BEGIN/END ausentes al ejecutar la sincronización | La herramienta los inserta en la posición definida (antes de `</manifest>` o `</dict>`) solo en modo escritura; en `--check` informa "bloque gestionado ausente" y falla |
| Marcadores duplicados o desordenados | La herramienta falla sin escribir y explica el problema |
| Fallo de análisis o pruebas en el proyecto temporal | `check_feature_portability` imprime la salida del paso fallido y sale con código distinto de cero; el directorio temporal se borra en `finally` |
| Violación de arquitectura | La prueba falla e imprime, por cada violación, archivo, URI y regla (Req. 12.9) |
| Import no resoluble (ruta relativa fuera de `lib/`) | `resolveImport` devuelve la ruta normalizada igualmente y el verificador la trata según su zona; nunca lanza |
| Cambios en el orden de los manifiestos | No es un error; cambia solo el orden del menú |

## Testing Strategy

### Enfoque dual

- **Pruebas de propiedades** (paquete `glados` ya presente en `pubspec.yaml`, no se implementa PBT desde cero): para las 14 propiedades anteriores, sobre funciones puras. Cada propiedad se implementa con **una sola** prueba de propiedades, configurada con un mínimo de 100 iteraciones (`Glados(..., ExploreConfig(numRuns: 100))` o `Glados.any.test` con `numRuns: 100`), y lleva un comentario con la etiqueta `Feature: feature-first-sensor-modules, Property <n>: <texto>`.
- **Pruebas de ejemplo y de arquitectura** sobre el repositorio real, para lo que no es propiedad universal.
- **Pruebas de integración** para CI y portabilidad.

### Ubicación de las pruebas

| Prueba | Ubicación |
|--------|-----------|
| Propiedades 1-4, 13, 14 (guardas) | `test/architecture/` (`import_checker_properties_test.dart`, `structure_checker_properties_test.dart`, `docs_deps_checker_properties_test.dart`) |
| Propiedades 5-8 (registro) | `test/app/feature_registry_properties_test.dart` (prueba del kernel de la app, queda en `test/`) |
| Propiedades 9-12 (sincronización) | `test/tool/platform_sync_properties_test.dart` |
| Guardas sobre el repositorio real | `test/architecture/repo_guards_test.dart`, que alimenta los verificadores con el árbol real |
| Pruebas de cada feature | `lib/features/<id>/test/{domain,data,presentation}/`, con dobles en `lib/features/<id>/test/support/` |

### Generadores

- `Any.featureId`: cadenas `snake_case` válidas y únicas por árbol.
- `Any.syntheticTree`: árbol con N features, archivos por capa, imports legales generados según la tabla de reglas.
- `Any.violationInsertion`: elige una regla, un archivo origen válido y un destino prohibido; formatea el import como ruta relativa, `package:hardware/...` o `export`. Genera además imports legales que se parecen a violaciones (por ejemplo, `package:hardware_fake/...`, nombres de carpeta similares a `features`, `dart:async`) para detectar falsos positivos.
- `Any.fragmentSet`: entradas de Android e iOS a partir de un vocabulario pequeño, para forzar solapamientos entre features.
- `Any.managedFile`: texto arbitrario antes y después, con o sin bloque gestionado (el texto arbitrario no contiene los marcadores).
- `Any.manifestList`: manifiestos falsos con `ComponentId` distintos, fábricas con contadores.

### Pruebas de ejemplo y de humo

- Estructura real: 21 carpetas, subdirectorios requeridos, `README.md`, manifiesto y catálogo completo (Req. 1, 12.6, 12.7).
- El kernel contiene los archivos de la lista del Req. 3.2 y `lib/shared/README.md` existe (Req. 3.2, 3.5).
- El kernel no usa valores de `ComponentId` salvo en la declaración (Req. 3.4).
- Cada feature expone una sola constante `FeatureManifest` (Req. 5.2).
- Instantánea de comportamiento: tarjetas, rutas, matriz 21×6 y temas de teoría coinciden con `behavior_baseline.json` (Req. 5.3-5.5, 8.6, 9.1-9.3, 10.10).
- Registros de servicios: el conjunto de tipos registrados tras `register()` es igual al de `HardwareRegistry._registerAll` previo (Req. 5.4).
- Equivalencia de declaraciones nativas: el conjunto de permisos y claves de `AndroidManifest.xml` e `Info.plist` tras sincronizar es igual al previo a la migración (Req. 7.10); `platform_config_test.dart` sigue en verde (Req. 7.11).
- Pruebas existentes migradas: `hardware_registry_test` pasa a probar `FeatureRegistry` con la misma semántica de 500 ms (Req. 6.9); `import_rules_test`, `startup_isolation_test`, `pubspec_dependencies_test` y `code_insight_sources_test` se actualizan a las nuevas rutas (Req. 12.11); `startup_isolation_test` registra los 21 manifiestos reales y comprueba que no hay llamadas a plugins (Req. 16.3).
- Ciclo de vida: las pruebas de `demo_lifecycle` y `lifecycle_coordinator` se mantienen y cubren la pausa en segundo plano y la liberación al cerrar (Req. 16.4, 16.5, 9.6).
- Páginas dirigidas por manifiesto: `TheoryPage` y `PermissionsDebugPage` leen del registro (Req. 8.7, 9.7); la ruta desconocida muestra `FeatureUnavailablePage`.
- Contenido de cada feature: las pruebas actuales (por ejemplo `accelerometer_bloc_test.dart`, `accelerometer_view_test.dart`, `tilt_and_peak_properties_test.dart`) se mueven con `git mv` y se conservan; el número total de pruebas no baja (Req. 10.2, 11.2).

### Pruebas de integración

- `flutter test lib/features/<id>/test` pasa con solo el feature y el kernel presentes: CI ejecuta la herramienta de portabilidad para `accelerometer` y `gps` (Req. 11.6, 13.6). Las 21 se pueden ejecutar bajo demanda con `dart run tool/check_feature_portability.dart`.
- `dart run tool/sync_platform_declarations.dart --check` en CI (Req. 7.5, 15.3).
- `flutter analyze` y `flutter test` completos tras cada feature migrado (Req. 10.1, 10.2, 10.4).

### Por qué no todo es PBT

Las comprobaciones de ubicación de archivos, CI, copia de proyectos y comparación con la instantánea base trabajan sobre un repositorio concreto y finito, o sobre procesos externos (`flutter`), y su comportamiento no varía con la entrada. Para ellas, 100 iteraciones no encuentran más errores que 1 o 2 ejemplos, por lo que se usan pruebas de ejemplo o de integración. El PBT se reserva para las funciones puras donde la variación de entrada es grande (árboles de imports, conjuntos de fragmentos, listas de manifiestos).
