# Feature: Barómetro

Módulo para la medición de presión atmosférica ambiental en hectopascales (hPa).

## Estructura
- `domain/`: Modelo `BarometerSample` y contrato `BarometerService`.
- `data/`: Integración con `sensors_plus` para lectura barométrica continua.
- `presentation/`: BLoC con limitación de frecuencia y vista adaptada con formateo decimal.
- `theory/`: Principios de la fórmula barométrica y estimación de altitud.
- `barometer_feature.dart`: Manifiesto para auto-registro del feature.
