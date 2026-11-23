# Feature: Sensor de Proximidad

Módulo para la lectura del sensor de proximidad hardware (típicamente infrarrojos en smartphones Android).

## Estructura
- `domain/`: Contrato `ProximityService` que emite `Result<bool>` (cerca/lejos).
- `data/`: Implementación `RealProximityService` conectada al `EventChannel('hardware/proximity')`.
- `presentation/`: BLoC y vista reactiva para informar si hay un objeto cercano.
- `theory/`: Contenido teórico didáctico.
- `proximity_feature.dart`: Manifiesto del módulo con registro en el inyector de dependencias.
