# Feature: Conectividad y Red

Módulo autónomo para monitorización de interfaces de red activas (Wi-Fi, Móvil, Ethernet, VPN, Bluetooth), lectura de SSID (con permisos correspondientes) y dirección IP local.

## Contenido

- `domain/`: Interfaces `NetworkService`, entidades `NetworkInfo`, `NetworkKind`, `SsidUnavailableCause`.
- `data/`: `RealNetworkService` basado en `connectivity_plus` y `network_info_plus`.
- `presentation/`: `NetworkBloc`, `NetworkView` y cadenas en español.
- `theory/`: Conceptos sobre conectividad federada y privacidad de identificadores de red.
- `platform/`: Fragmentos de permisos para Android (`ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`, `INTERNET`).
