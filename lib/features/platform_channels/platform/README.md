# Fragmentos de plataforma para Platform Channels

Este módulo contiene:
- `native/device_info.dart`: esquema Pigeon para generar el código tipado.
- `native/android/`: registradores Kotlin para `DeviceInfo` y `Ticker` EventChannel.
- `native/ios/`: registradores Swift para `DeviceInfo` y `Ticker` EventChannel.

Para regenerar las interfaces Pigeon:
```bash
dart run pigeon --input pigeons/device_info.dart
```
