# Feature: Giroscopio

Módulo para la captura de velocidad angular en 3 ejes (X, Y, Z) en rad/s.

## Estructura
- `domain/`: Modelo `GyroscopeSample` y contrato `GyroscopeService`.
- `data/`: Implementación con el plugin `sensors_plus` y mapeo tipado de fallos.
- `presentation/`: BLoC con limitación de frecuencia y vista con visualización de ejes.
- `theory/`: Contenido educativo sobre giróscopos y orientación espacial.
- `gyroscope_feature.dart`: Manifiesto para auto-registro del feature.
