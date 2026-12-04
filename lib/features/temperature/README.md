# Feature: Temperatura del Dispositivo (`temperature`)

Lectura nativa de temperatura y estado térmico separando explícitamente **3 DataSources independientes** sin dependencias externas:

1. **`dart:ffi` ([temperature_ffi_datasource.dart](data/temperature_ffi_datasource.dart))**: llamada síncrona directa a C ([temperature.c](platform/native/temperature.c)) sin serialización (`libtemperature.so` en Linux / `temperature.dll` en Windows).
2. **`MethodChannel` ([temperature_channel_datasource.dart](data/temperature_channel_datasource.dart))**: mensajería asíncrona con `StandardMessageCodec` hacia Kotlin (`BatteryManager` + `PowerManager`) y Swift (`ProcessInfo.thermalState`).
3. **Web JS Interop ([temperature_web_datasource.dart](data/temperature_web_datasource.dart))**: `PressureObserver` (W3C Compute Pressure API).
