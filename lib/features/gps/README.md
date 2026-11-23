# Feature: GPS y Geolocalización

Módulo autónomo para lectura de coordenadas geográficas, altitud, precisión, velocidad y rastreo en tiempo real, con soporte alternativo de estimación por IP (con consentimiento explícito).

## Contenido

- `domain/`: Entidades de posición (`GeoPosition`), interfaces de servicio (`GpsService`, `IpLocationService`).
- `data/`: Implementación real sobre `geolocator` y servicio HTTP por IP.
- `presentation/`: BLoC y vista con control de permisos, precisión y filtro de distancia.
- `theory/`: Conceptos teóricos sobre GPS y consumo energético.
- `platform/`: Fragmentos para Android (`ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`) e iOS (`NSLocationWhenInUseUsageDescription`).
