# Feature: Sensor de Luz Ambiental

Módulo para la captura de lecturas de iluminancia ambiental en lux (lx).

## Estructura
- `domain/`: Interfaz de servicio `LightSensorService` y reglas de clasificación de iluminancia y detectores de tapar/destapar el sensor (`CoverDetector`, `UncoverDetector`).
- `data/`: Servicio real vía EventChannel `hardware/light`.
- `presentation/`: BLoC y vista que formatea lux con soporte de accesibilidad y ciclo de vida.
- `theory/`: Conceptos teóricos de iluminancia y fotosensores.
- `light_sensor_feature.dart`: Manifiesto para auto-registro del feature.
