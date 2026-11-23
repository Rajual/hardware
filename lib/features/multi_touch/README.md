# Feature: Multi-touch y Refresco de Pantalla

Módulo autónomo para detección y conteo de punteros táctiles simultáneos, clasificación de gestos y medición en tiempo real de la tasa de refresco (Hz).

## Estructura
- `domain/`: Reglas puras de reducción de eventos de puntero y cálculo de frecuencia de fotogramas.
- `presentation/`: BLoCs/Cubits para punteros y refresco de pantalla, vistas interactivas con tabs de gestos y Hz.
- `theory/`: Contenido educativo sobre eventos táctiles y pipeline de renderizado de Flutter.
- `multi_touch_feature.dart`: Manifiesto del módulo para auto-registro.
