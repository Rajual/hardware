# Guía de Arquitectura Feature-First (`lib/features/`)

Esta guía describe los principios de diseño, la estructura modular y el protocolo para mover o añadir funcionalidades de hardware en la aplicación.

---

## 1. Principios Fundamentales

1. **Aislamiento Vertical Estricto**:
   Cada sensor o capacidad de hardware reside en una carpeta independiente dentro de `lib/features/<feature_id>/`.
   **Regla de oro**: Un feature jamás debe importar directa ni indirectamente código de otro feature.

2. **Capa Compartida Neutra (`lib/shared/` y `lib/core/`)**:
   El núcleo compartido proporciona abstracciones base (`FeatureManifest`, adaptadores de streams, temas, ciclo de vida, gateways de permisos).
   **Regla de oro**: Ningún archivo dentro de `lib/shared/` ni `lib/core/` puede importar `lib/features/`.

3. **Catálogo Único (`lib/app/features_catalog.dart`)**:
   Es el único punto del proyecto autorizado a importar los manifiestos de todos los features (`FeatureManifest`). A partir de esta lista se construyen el menú principal, las rutas dinámicas, la inyección de dependencias (`GetIt`) y la matriz de soporte.

4. **Arranque Aislado (Lazy Access)**:
   Durante el arranque de la aplicación no se solicita ningún permiso ni se inicializa hardware de forma ansiosa. Las dependencias se registran como lazy singletons o factories.

5. **Política Real-Only (Cero Mocks en Producción)**:
   Si el hardware no está presente o falla la plataforma, el servicio retorna un `HardwareFailure` tipado (`UnsupportedFailure`, `PermissionFailure`, `DeviceBusyFailure`, etc.), nunca datos simulados en tiempo de ejecución.

---

## 2. Anatomía de un Feature Portable

Cada módulo `lib/features/<feature_id>/` cuenta con la siguiente estructura estandarizada:

```
lib/features/<feature_id>/
├── domain/                      # Capa de Dominio pura (Dart puro)
│   ├── <feature>_service.dart   # Contrato abstracto del servicio
│   └── <feature>_model.dart     # Entidades inmutables y Value Objects
├── data/                        # Capa de Datos (Implementación nativa)
│   └── real_<feature>_service.dart # Implementación real usando plugins
├── presentation/                # Capa de Presentación
│   ├── bloc/                    # Estado y eventos (flutter_bloc)
│   │   ├── <feature>_bloc.dart
│   │   ├── <feature>_event.dart
│   │   └── <feature>_state.dart
│   └── view/                    # Widgets interactivos y vistas
│       └── <feature>_view.dart
├── theory/                      # Contenido Teórico y Lecciones
│   └── <feature>_theory.dart    # Explicación del sensor y código real
├── platform/                    # Fragmentos de configuración nativa
│   ├── android/AndroidManifest.fragment.xml
│   └── ios/Info.plist.fragment
├── <feature>_feature.dart       # Manifiesto (FeatureManifest) y DI
└── README.md                    # Documentación específica del módulo
```

---

## 3. ¿Cómo mover un sensor a otro proyecto?

Si deseas usar un sensor (por ejemplo, `lib/features/camera/`) en una nueva aplicación Flutter:

### Paso 1: Copiar la carpeta del feature
Copia `lib/features/<feature_id>/` directamente en tu nuevo proyecto.

### Paso 2: Copiar el núcleo compartido
Asegúrate de copiar `lib/shared/` y `lib/core/` (o los contratos equivalentes de `FeatureManifest`, `HardwareFailure`, `PermissionGateway`).

### Paso 3: Agregar las dependencias en `pubspec.yaml`
Revisa el `README.md` del módulo copiado para verificar las dependencias necesarias (ej. `camera`, `flutter_bloc`, `get_it`, `fpdart`) y agrégalas a tu `pubspec.yaml`.

### Paso 4: Declarar permisos de plataforma
Abre los fragmentos en `platform/` del feature e integra las líneas correspondientes en:
- `android/app/src/main/AndroidManifest.xml`
- `ios/Runner/Info.plist`

### Paso 5: Registrar el feature
En tu aplicación, agrega el manifiesto (`cameraFeature`) a tu lista de features:
```dart
final features = [
  cameraFeature,
];
FeatureRegistry(features).registerServices(locator);
```

---

## 4. Herramientas de Verificación Automática

El proyecto incluye scripts en `tool/` para asegurar que ningún cambio rompa la portabilidad:

- **Comprobar portabilidad y aislamiento**:
  ```bash
  dart run tool/check_feature_portability.dart
  ```
  Verifica que no existan importaciones cruzadas, que el dominio sea puro y que los plugins residan únicamente en `data/`.

- **Verificar sincronización de permisos**:
  ```bash
  dart run tool/sync_platform_declarations.dart
  ```
  Comprueba que todos los permisos declarados en los fragmentos `platform/` estén presentes en los manifiestos reales de Android e iOS.
