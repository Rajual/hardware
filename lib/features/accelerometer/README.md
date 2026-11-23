# Feature: Acelerómetro (`accelerometer`)

Módulo vertical autocontenido para el sensor de acelerómetro, medición de inclinación (nivel de burbuja) y retos interactivos de orientación y picos.

## Estructura

- `accelerometer_feature.dart`: Manifiesto público `accelerometerFeature`.
- `domain/`:
  - `accelerometer_service.dart`: Interfaz del servicio.
  - `accel_sample.dart`: Entidad de muestra con coordenadas X, Y, Z.
  - `tilt_rules.dart`: Cálculo trigonométrico de ángulo de inclinación y detectores de postura (`flat`, `tilted`).
  - `peak_rules.dart`: Detección de picos y sacudidas.
  - `accelerometer_challenge.dart`: Reto guiado interactivo de acelerómetro.
- `data/`:
  - `real_accelerometer_service.dart`: Implementación real basada en `sensors_plus`.
- `presentation/`:
  - `bloc/`: `AccelerometerBloc`, eventos y estados.
  - `view/`: `AccelerometerView` basada en `InteractiveDemoTemplate`.
  - `widgets/`: `IndicadorAcelerometro`.
- `theory/`:
  - `accelerometer_theory.dart`: Tema teórico y fragmento de código auditado (`CodeInsight`).
- `platform/`:
  - Fragmentos para Android e iOS, y `pubspec_dependencies.yaml`.
- `test/`:
  - Pruebas unitarias de BLoC, de widgets y basadas en propiedades.

## Dependencias
- `sensors_plus: ^7.1.1`

## Archivos del Kernel Utilizados
- `lib/core/lifecycle/lifecycle_coordinator.dart`
- `lib/core/rate/ui_rate_limiter.dart`
- `lib/core/theme/app_theme.dart`
- `lib/shared/feature/feature_manifest.dart`
- `lib/shared/feature/component_id.dart`

## Cómo mover este sensor a otro proyecto
1. Copiar la carpeta `lib/features/accelerometer/`.
2. Asegurar que el proyecto destino cuente con el Shared Kernel (`lib/core/` y `lib/shared/`).
3. Añadir `sensors_plus: ^7.1.1` al `pubspec.yaml` destino.
4. Incluir `NSMotionUsageDescription` en `ios/Runner/Info.plist`.
5. Importar y añadir `accelerometerFeature` al catálogo de features de la aplicación.
