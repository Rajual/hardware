# Guía Didáctica: Testing y Evaluación de Rendimiento en Hardware Nativo con Flutter

Esta guía explica **con palabras sencillas y analogías cotidianas** cómo probar aplicaciones Flutter que usan sensores y APIs nativas del dispositivo, y cómo medir su rendimiento real sin engañarse con los números de desarrollo.

---

## Parte 1: ¿Cómo se testea el hardware nativo?

Probar una app que usa cámara, GPS, Bluetooth o temperatura es como probar un **avión**: no esperas a estar volando a 10.000 metros para ver si un botón funciona. Primero pruebas cada pieza en el laboratorio, luego en un simulador de vuelo y por último en el avión real.

![Pirámide de Pruebas en Hardware Nativo](assets/testing_pyramid_hardware.svg)

### Los 4 niveles de prueba (de más rápido a más real)

| Nivel | Analogía | Qué prueba | Herramienta en este proyecto |
| :--- | :--- | :--- | :--- |
| **1. Laboratorio Dart** | Probar el velocímetro sobre una mesa | Reglas matemáticas, límites, validaciones | `flutter test` (`test/domain/`, `test/core/`) |
| **2. Mensajero Simulado** | Un actor de doblaje que responde por el teléfono | `MethodChannel`, errores y timeouts | `TestDefaultBinaryMessengerBinding` |
| **3. Código Nativo** | Probar el motor fuera del avión | Código en C, Kotlin y Swift por separado | JUnit, XCTest, compilación C/NDK |
| **4. Dispositivo Real** | Vuelo real con piloto | Sensor físico, permisos y pantalla | `integration_test` + `adb emu` |

![Flujo de pruebas en 4 niveles](assets/testing_flow_pipeline.svg)

### Técnicas clave explicadas fácil

1. **Mocks (Actores de doblaje)**
   - **Qué son**: en lugar de depender de una cámara o un GPS real durante las pruebas automáticas, colocamos un «doble» que devuelve lecturas controladas o errores a propósito.
   - **Para qué sirve**: comprobar qué pasa si el usuario niega el permiso, si el sensor no existe o si se desconecta a mitad de uso (ver `test/support/mocks/flaky_sensor_services.dart`).

2. **Property-Based Testing (Pruebas de choque con 100 escenarios)**
   - **Qué son**: en vez de probar un solo caso (`25 °C`), el test genera automáticamente **100 valores aleatorios** (negativos, gigantes, nulos) para verificar que la app nunca se rompe.
   - **En este repo**: `test/core/sensor/rate_limit_properties_test.dart` y `test/domain/rules/`.

3. **Simulación del Puente (`TestDefaultBinaryMessengerBinding`)**
   - **Qué es**: intercepta los mensajes que Flutter envía por `MethodChannel` hacia Android/iOS para responder desde el propio test sin necesitar un celular conectado.
   - **En este repo**: `test/core/platform/device_hardware_probe_test.dart` y `test/data/native/device_info_channel_test.dart`.

4. **Inyección de hardware en Emulador Android (sin mover el teléfono)**
   Con `adb` puedes simular sensores desde la terminal:
   ```bash
   # Simular temperatura de batería a 38.5 °C
   adb shell dumpsys battery set temp 385

   # Simular ubicación GPS
   adb emu geo fix -74.08 4.61

   # Simular lectura de acelerómetro
   adb emu sensor set acceleration 0:9.81:0
   ```

5. **Guardas de arquitectura y configuración nativa**
   Verifican automáticamente que ningún permiso falte en `AndroidManifest.xml` o `Info.plist` y que los archivos nativos de cada feature estén sincronizados:
   ```bash
   dart run tool/sync_platform_declarations.dart --check
   dart run tool/check_feature_portability.dart
   ```

---

## Parte 2: ¿Cómo evaluar el rendimiento de la app?

> **Regla de oro:** nunca midas velocidad en modo `debug`. En `debug` Flutter lleva «ruedas de entrenamiento» (compilación en vivo y chequeos extra) que lo hacen mucho más lento. Mide siempre en **`--profile`** (para ver gráficos) o **`--release`** (velocidad real de tienda).

### 1. La regla de los 16 milisegundos (Fluidez / FPS)
- Una pantalla normal dibuja **60 fotos por segundo (60 FPS)**. Eso significa que Flutter tiene solo **16.6 ms** para calcular y pintar cada foto.
- Si leer un sensor o dibujar una gráfica tarda más de **16.6 ms**, el usuario nota un pequeño tirón (**jank**).
- **Cómo medirlo**:
  ```bash
  flutter run --profile
  ```
  Y abrir **Flutter DevTools → Performance** para revisar que las barras **UI** y **Raster** se mantengan debajo de la línea roja de `16.6 ms`.

![La regla de los 16.6 ms y presupuesto de 60 FPS](assets/perf_1_frame_budget_16ms.svg)

### 2. `MethodChannel` vs `dart:ffi` vs `Isolate.run`
- **`MethodChannel` (Carta con traductor)**: cada mensaje se empaqueta (`StandardMessageCodec`), cruza al hilo nativo en Kotlin/Swift y vuelve empacado. Tarda entre **50 y 300 µs** (ideal para llamadas puntuales como pedir un permiso o leer batería).
- **`dart:ffi` (Llamada directa a C)**: Dart llama a la función en C directamente en memoria, sin empaquetar nada. Tarda entre **0.1 y 2 µs** (cientos de veces más rápido).
- **`Isolate.run` (Cocinar en otra cocina)**: si una función C tarda mucho (por ejemplo `fib(45)`), ejecutarla en un *Isolate* separado evita congelar la pantalla aunque el trabajo sea pesado.

![Comparación de rendimiento MethodChannel vs dart:ffi vs Isolate.run](assets/performance_bridge_comparison.svg)

### 3. Control de avalancha de sensores (*Backpressure* / *Rate Limiter*)
- **Analogía**: un grifo (el acelerómetro) puede soltar **200 gotas por segundo**, pero nuestra pantalla solo necesita **30 gotas por segundo** para verse fluida.
- Si no ponemos un **embudo** (`UiRateLimiter`), Flutter intentaría redibujar la pantalla 200 veces por segundo y agotaría la batería.
- **Cómo evaluarlo**: comprobar con `test/core/sensor/ui_rate_limiter_properties_test.dart` y **DevTools → Rebuild Stats** que los widgets no se reconstruyan más de 30 veces por segundo.

![Control de avalancha de sensores mediante embudo UiRateLimiter](assets/perf_3_backpressure_funnel.svg)

### 4. Memoria y Fugas (*Memory Leaks*)
- **Analogía**: si entras a la pantalla de Cámara o Bluetooth y el sistema te presta memoria o canales nativos, al salir debes devolverlos todos. Si olvidas cerrar una suscripción o liberar una referencia JNI/FFI, la memoria sube cada vez que entras y sales.
- **Cómo comprobarlo**:
  1. Abrir **DevTools → Memory**.
  2. Entrar y salir 10 veces seguidas de una demo (`Camera`, `Audio`, `Temperature`, `PlatformViews`).
  3. Pulsar el botón **GC** (recolección de basura) y verificar que la memoria vuelve al nivel inicial.

![Memoria sana vs fuga de memoria en escala ascendente](assets/perf_4_memory_leaks.svg)

### 5. Comandos rápidos de evaluación en Android
```bash
# Ver porcentaje de frames lentos (jank) en Android
adb shell dumpsys gfxinfo com.example.hardware framestats

# Ver memoria RAM usada (Java, Nativa C/C++ y Gráficos)
adb shell dumpsys meminfo com.example.hardware

# Ejecutar todas las pruebas unitarias, de contratos y arquitectura
flutter test

# Ejecutar solo los 6 ejemplos didácticos (uno por cada mecanismo nativo)
flutter test test/examples/
```

![Panel rápido de comandos de evaluación en Android y pruebas](assets/perf_5_android_devtools_adb.svg)

---

## Parte 3: Ejemplos listos para presentar en `test/examples/`

| Mecanismo nativo | Ejemplo ejecutable | Qué demuestra |
| :--- | :--- | :--- |
| **Plugin federado** | [01_federated_plugin_test.dart](../test/examples/01_federated_plugin_test.dart) | Doble de `battery_plus` y mapeo de `UnsupportedFailure` |
| **`MethodChannel`** | [02_method_channel_test.dart](../test/examples/02_method_channel_test.dart) | `TestDefaultBinaryMessengerBinding` sobre `hardware/temperature` |
| **`EventChannel`** | [03_event_channel_test.dart](../test/examples/03_event_channel_test.dart) | `setMockStreamHandler` y cancelación limpia del stream |
| **`dart:ffi`** | [04_ffi_test.dart](../test/examples/04_ffi_test.dart) | Inyección de puntero C, respaldo NDK y oráculo Dart vs C |
| **Direct JNI** | [05_direct_jni_test.dart](../test/examples/05_direct_jni_test.dart) | Guarda de plataforma fuera de Android sin runtime ART |
| **Platform Views** | [06_platform_views_test.dart](../test/examples/06_platform_views_test.dart) | `testWidgets` de `PlatformViewsView` con override de soporte |
