# Feature: Magnetómetro

Módulo para la medición del campo magnético triaxial en µT y cálculo de la orientación magnética (brújula).

## Estructura
- `domain/`: Modelo `MagnetometerSample` y contrato `MagnetometerService`.
- `data/`: Integración con `sensors_plus` para lectura de eventos magnéticos.
- `presentation/`: BLoC y vista que incluye la rosa de los vientos con rotación en tiempo real.
- `theory/`: Principios de magnetometría y declinación magnética.
- `magnetometer_feature.dart`: Manifiesto para auto-registro del feature.
