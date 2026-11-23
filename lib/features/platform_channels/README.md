# Módulo de Platform Channels (`platform_channels`)

Módulo vertical autocontenido para comunicación nativa bidireccional mediante `MethodChannel` tipado con Pigeon y `EventChannel` nativo.

## Contenido
- `domain/`: contratos `DeviceInfoChannel`, `NativeTickerChannel` y entidad `DeviceInfo`.
- `data/`: `RealDeviceInfoChannel`, `RealNativeTickerChannel` y DTOs generados con Pigeon.
- `presentation/`: `PlatformChannelsCubit`, vista interactiva y tarjeta de plugins federados.
- `theory/`: teoría sobre canales de plataforma y arquitectura federada.
- `platform/`: esquema Pigeon y código nativo para Android (Kotlin) e iOS (Swift).

## Cómo mover este módulo a otro proyecto
1. Copia `lib/features/platform_channels/` a tu proyecto.
2. Copia los archivos de `platform/native/android/` a tu directorio Android Kotlin.
3. Copia los archivos de `platform/native/ios/` a tu Runner en iOS.
4. Registra `platformChannelsFeature` en tu catálogo.
