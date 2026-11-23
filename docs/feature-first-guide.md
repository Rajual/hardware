# Guía de Arquitectura Feature-First (`lib/features/`)

Esta guía describe los principios de diseño, la estructura modular y el protocolo para presentar, mover o añadir módulos de hardware en la aplicación.

---

## 1. Principios Fundamentales

1. **Aislamiento Vertical Estricto**:
   Cada sensor o capacidad de hardware reside en una carpeta independiente dentro de `lib/features/<feature_id>/`.
   **Regla de oro**: un feature jamás importa directa ni indirectamente código de otro feature.

2. **Núcleo Compartido Consolidado (`lib/core/`)**:
   El núcleo compartido está organizado en **7 submódulos** con fronteras estrictas verificadas por test (`test/architecture/import_rules_test.dart`):
   - `lib/core/design_system/` — único lugar dentro de `lib/core/` autorizado a importar `package:flutter/material.dart` (Regla `R3.4`).
   - `lib/core/feature/` — contratos `FeatureManifest`, `ComponentId`, `HardwareFailure`, `TheoryTopic` y `NativeSetupSpec`.
   - `lib/core/infra/` — contenedor DI (`GetIt`) y logger seguro con enmascaramiento de PII.
   - `lib/core/learning/` — `CodeInsight`, retos interactivos y reglas pedagógicas.
   - `lib/core/permissions/` — `PermissionGateway` unificado y flujo de permisos en runtime.
   - `lib/core/platform/` — `Availability`, `SupportMatrix`, `LifecycleCoordinator` y sondas nativas.
   - `lib/core/sensor_stream/` — adaptadores de streams, `UiRateLimiter` y validadores.
   **Regla de oro**: ningún archivo dentro de `lib/core/` puede importar `lib/features/`.

3. **Catálogo Único (`lib/app/features_catalog.dart`)**:
   Es el único punto autorizado a importar los manifiestos de todos los features (`FeatureManifest`). A partir de él se construyen el menú principal, rutas, inyección de dependencias (`GetIt`), temas teóricos y matriz de soporte.

4. **Arranque Aislado (Lazy Access)**:
   Durante el arranque no se solicita ningún permiso ni se inicializa hardware de forma ansiosa.

5. **Política Real-Only (Cero Mocks en Producción)**:
   Si un dispositivo carece de un sensor o falla la plataforma, el servicio retorna un `HardwareFailure` tipado (`UnsupportedFailure`, `PermissionFailure`, `DeviceBusyFailure`, etc.), nunca datos inventados.

---

## 2. Anatomía Canónica de un Feature Portable

Todos los 21 módulos en `lib/features/<feature_id>/` siguen exactamente la misma estructura verificada por CI:

```text
lib/features/<feature_id>/
├── domain/                                  # Dart puro (sin Flutter ni plugins)
│   ├── <feature>_service.dart               # Contrato abstracto
│   └── <feature>_model.dart                 # Entidades inmutables
├── data/                                    # Único lugar autorizado para plugins / JNI / FFI
│   └── real_<feature>_service.dart
├── presentation/                            # UI + estado (flutter_bloc), sin importar data/ ni plugins
│   ├── bloc/
│   └── view/
├── theory/                                  # Teoría in-app + NativeSetupSpec (Flutter/Android/iOS)
│   └── <feature>_theory.dart
├── platform/                                # Fuente de verdad de configuración de plataforma
│   ├── pubspec_dependencies.yaml            # Versiones exactas verificadas contra pubspec.yaml
│   ├── android/
│   │   └── AndroidManifest.fragment.xml     # <uses-permission> y <uses-feature>
│   ├── ios/
│   │   ├── Info.plist.fragment              # Claves NS*UsageDescription
│   │   └── Podfile.fragment                 # (Si usa permission_handler en iOS)
│   └── native/                              # (Si tiene código Kotlin / Swift / C propio)
├── <feature>_feature.dart                   # Manifiesto (FeatureManifest) y DI
└── README.md                                # Guía completa Flutter + Nativo del módulo
```

---

## 3. ¿Cómo mover un hardware a otro proyecto?

1. **Copia la carpeta del feature**: `lib/features/<feature_id>/`.
2. **Copia el núcleo compartido**: `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure` y `PermissionGateway`).
3. **Agrega las dependencias de `platform/pubspec_dependencies.yaml`** a tu `pubspec.yaml`.
4. **Integra la configuración nativa** usando:
   - `platform/android/AndroidManifest.fragment.xml` → `android/app/src/main/AndroidManifest.xml`
   - `platform/ios/Info.plist.fragment` → `ios/Runner/Info.plist`
   - `platform/ios/Podfile.fragment` (si existe) → `ios/Podfile`
   - `platform/native/` (si existe) → `MainActivity.kt` / `AppDelegate.swift` / `build.gradle.kts` / `CMakeLists.txt`
5. **Registra el manifiesto** en tu lista de features (`FeatureRegistry(features).registerServices(locator)`).

---

## 4. Herramientas de Verificación Automática

```bash
# Portabilidad, aislamiento vertical y pureza de capas
dart run tool/check_feature_portability.dart

# Sincronización 1:1 de AndroidManifest, Info.plist, pubspec.yaml y código nativo espejo
dart run tool/sync_platform_declarations.dart --check

# Análisis estático y suite completa de pruebas
flutter analyze && flutter test
```
