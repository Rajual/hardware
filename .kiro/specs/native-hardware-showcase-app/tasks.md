# Implementation Plan: Native Hardware Showcase App

## Overview

Implementación incremental en Dart/Flutter siguiendo Clean Architecture (`domain`, `data`, `presentation`, `core`). Primero se construyen las reglas puras y utilidades (fáciles de probar con propiedades), luego las interfaces y las tres demos prioritarias (Biometría, Acelerómetro, GPS), después el resto de demos, la integración nativa y, al final, el cableado de DI y rutas, la accesibilidad y las pruebas transversales.

## Tasks

- [x] 1. Configuración del proyecto y modelos base
  - [x] 1.1 Configurar dependencias y plataformas
    - Añadir con `flutter pub add` las dependencias del diseño (estado/DI, hardware y desarrollo: `glados`, `bloc_test`, `mocktail`, `pigeon`, `ffigen`)
    - Ejecutar `flutter create --platforms=web,macos,windows,linux .` para generar las carpetas faltantes
    - Ajustar `analysis_options.yaml`
    - _Requisitos: 15.1, 18.10_

  - [x] 1.2 Crear estructura de capas y modelos de dominio
    - Crear carpetas `core/`, `domain/`, `data/`, `presentation/`
    - Definir `HardwareFailure` (sealed y subtipos), `Result<T>`, `ComponentId` (21), `Availability`, `PermissionState`, `SamplingRate`, `AccuracyLevel`, `AccelSample`, `GeoPosition`, `BiometricCapability`, `DeviceInfo` (`toMap`/`fromMap`), `HardwareCardModel`, `PointerState`, `TheoryTopic`, `SensitiveValue`
    - _Requisitos: 15.1, 15.2, 15.7, 1.1_

- [x] 2. Reglas puras de dominio
  - [x] 2.1 Implementar validadores y normalizadores
    - Crear en `domain/rules/`: `layoutFor`, `formatAxis`, `indicatorOffset`, `compassDegrees`, `clampZoom`, `clampDistanceFilter`, `validateCoordinates`, `validateLength`, `validateFibInput`, `normalizeDb`, `normalizeBattery`, `shouldStopRecording`
    - _Requisitos: 1.8, 4.2, 4.3, 5.2, 5.5, 6.6, 6.8, 7.4, 8.12, 9.1, 9.6, 10.1, 10.4, 10.5, 11.6, 11.7_

  - [x] 2.2 Escribir pruebas de propiedades de las reglas numéricas y de validación
    - **Property 3: La distribución depende del ancho**
    - **Property 8: Formato de ejes con dos decimales**
    - **Property 9: El desplazamiento del indicador es proporcional y limitado**
    - **Property 10: Validación de coordenadas y filtro de distancia**
    - **Property 12: Límite de duración de grabación**
    - **Property 13: El zoom se mantiene en el rango de la cámara**
    - **Property 14: La orientación de la brújula está en 0–359**
    - **Property 17: Validadores de longitud**
    - **Property 18: Normalización de nivel de audio y de batería**
    - Una prueba `glados` por propiedad, mínimo 100 iteraciones
    - **Validates: Requisitos 1.8, 4.2, 4.3, 5.2, 5.5, 6.6, 6.8, 7.4, 8.12, 9.1, 9.6, 10.1, 10.4, 10.5**

  - [x] 2.3 Implementar reductor de punteros y tasa de refresco
    - `reducePointers(state, event)` con gestos (toque, doble toque, pellizco, rotación, arrastre)
    - `refreshRateHz(frameDurations)`
    - _Requisitos: 7.9, 7.10, 7.11_

  - [x] 2.4 Escribir pruebas de propiedades de punteros y refresco
    - **Property 15: El contador de punteros nunca es negativo**
    - **Property 16: Tasa de refresco a partir de duraciones de fotograma**
    - **Validates: Requisitos 7.9, 7.10, 7.11**

  - [x] 2.5 Implementar reglas de decisión
    - `shouldUseMock`, `canOpenDemo`, `cardLabel` (máx. 80 caracteres), `permissionFlow`, `ipFallbackDecision`, `deletionReport`
    - _Requisitos: 1.2, 1.3, 1.4, 5.10, 5.11, 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 12.8, 12.15, 14.3, 14.4, 14.9, 14.10, 15.4, 15.9, 15.10, 17.4, 18.1, 18.2_

  - [x] 2.6 Escribir pruebas de propiedades de las reglas de decisión
    - **Property 1: La etiqueta de la tarjeta contiene nombre, disponibilidad y permiso**
    - **Property 2: La apertura de una demo depende solo de la disponibilidad**
    - **Property 5: Selección de implementación**
    - **Property 11: El fallback por IP exige consentimiento**
    - **Property 22: Decisión del flujo de permisos**
    - **Property 27: El informe de borrado refleja los fallos**
    - **Validates: Requisitos 1.2, 1.3, 1.4, 5.10, 5.11, 12.2–12.8, 14.3, 14.4, 14.8–14.10, 15.4, 15.9, 15.10, 17.4, 18.1, 18.2**

- [x] 3. Detección de plataforma y disponibilidad
  - [x] 3.1 Implementar `PlatformSelector`, `SupportMatrix` y `AvailabilityResolver`
    - `currentPlatform({isWeb, target})` devuelve uno de los seis valores
    - Matriz const de 21×6 celdas según el diseño
    - `resolve(matrixValue, probe, hasMock)` y `resolveAll` con `timeout` de 3 s por componente y `Future.wait(eagerError: false)`
    - _Requisitos: 1.9, 2.1, 2.2, 2.3, 2.4, 2.5_

  - [x] 3.2 Escribir pruebas de la matriz, el selector y el resolvedor
    - **Property 4: Resolución de disponibilidad con respaldo**
    - Prueba exhaustiva de las 21×6 celdas y del selector para las 6 plataformas
    - **Validates: Requisitos 2.1, 2.2, 2.3, 2.4, 2.5, 16.3**

- [x] 4. Utilidades de núcleo
  - [x] 4.1 Implementar `UiRateLimiter`
    - Máximo 30 emisiones por segundo, determinista a partir de marcas de tiempo, conservando el orden
    - _Requisitos: 13.6_

  - [x] 4.2 Escribir prueba de propiedad del limitador
    - **Property 25: Limitación de frecuencia de la interfaz**
    - **Validates: Requisitos 13.6, 16.5**

  - [x] 4.3 Implementar `SecureLogger`
    - `mask(message, values)` con reemplazo exacto (sin distinguir mayúsculas) y patrones IPv4/IPv6, coordenadas, SSID y MAC
    - _Requisitos: 8.17, 14.1_

  - [x] 4.4 Escribir prueba de propiedad del registro seguro
    - **Property 26: El registro seguro no filtra datos sensibles**
    - **Validates: Requisitos 8.17, 14.1, 16.6**

  - [x] 4.5 Implementar `guard` y `guardStream`
    - Traducir cualquier excepción a `HardwareFailure`; `MissingPluginException` a `UnsupportedFailure`
    - _Requisitos: 2.8, 13.9, 15.7, 15.8_

  - [x] 4.6 Escribir prueba de propiedad de `guard`
    - **Property 6: Los servicios no propagan excepciones**
    - **Validates: Requisitos 2.8, 13.9, 15.7, 15.8**

- [x] 5. Interfaces de dominio
  - [x] 5.1 Definir las interfaces abstractas de los Servicio_Hardware
    - `BiometricService`, `AccelerometerService`, `GpsService`, `IpLocationService`, `PermissionGateway`, `CameraService`, `GyroscopeService`, `MagnetometerService`, `BarometerService`, `LightSensorService`, `ProximityService`, `NetworkService`, `BleService`, `NfcService`, `AudioRecorderService`, `AudioPlayerService`, `HapticsService`, `BatteryService`, `StorageService`, `DeviceInfoChannel`, `NativeTickerChannel`, `FibonacciService`
    - Sin importar Flutter ni plugins
    - _Requisitos: 15.2, 15.3, 15.7_

- [x] 6. Gestor de permisos
  - [x] 6.1 Implementar `PermissionGateway` real y mock
    - Mapeo plugin → `PermissionState`, etiquetas de texto distintas por estado
    - Devolver `notRequired` en Web/escritorio para permisos no gestionados
    - _Requisitos: 12.1, 12.15, 15.3_

  - [x] 6.2 Escribir pruebas del gestor de permisos
    - **Property 21: El mapeo de estados de permiso es total e inyectivo**
    - **Property 23: Plataformas web y de escritorio devuelven "no requerido"**
    - Pruebas de ejemplo para concedido, denegado y denegado permanentemente (consultar, solicitar, abrir ajustes)
    - **Validates: Requisitos 12.1, 12.15, 16.2, 16.7**

  - [x] 6.3 Implementar el flujo de permisos Just-In-Time en presentación
    - `PermissionFlowBloc` y `Dialogo_Justificacion`, reutilizables por todas las demos que requieren permiso
    - Acciones de reintentar, abrir ajustes (con mensaje si falla) y aviso de restricción
    - Reconsulta al volver a primer plano
    - Cero solicitudes durante el arranque
    - _Requisitos: 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 12.8, 12.9, 12.10, 12.11_

- [x] 7. Checkpoint - Verificar el núcleo
  - Asegurar que todas las pruebas pasan, consultar al usuario si surgen dudas.

- [x] 8. Demo de biometría
  - [x] 8.1 Implementar `RealBiometricService` y `MockBiometricService`
    - `local_auth` con mapeo de códigos de error a fallos tipados (no inscrita, bloqueo temporal/permanente, cancelación, tiempo agotado)
    - Solo `bool` o fallo hacia las capas superiores
    - Mock en Web/Linux
    - _Requisitos: 3.1, 3.2, 3.4, 3.5, 3.6, 3.7, 3.9, 14.5, 15.3_

  - [x] 8.2 Escribir prueba de propiedad del mapeo de errores biométricos
    - **Property 7: Mapeo de errores de biometría a fallos tipados**
    - **Validates: Requisitos 3.4, 3.5, 3.6, 3.7, 14.5**

  - [x] 8.3 Implementar `BiometricBloc`
    - Eventos `BiometricStarted`, `BiometricAuthRequested`, `BiometricSimulatedResult`
    - Estados `Loading`, `Ready`, `Authenticating`, `Result`, `Failure`
    - _Requisitos: 3.1, 3.2, 3.3, 3.5, 3.6, 3.7, 3.8, 15.5_

  - [x] 8.4 Escribir pruebas de `BiometricBloc`
    - `bloc_test` + `mocktail`: una prueba por evento (éxito) y una de fallo tipado
    - **Validates: Requisitos 3.1–3.8, 16.1**

  - [x] 8.5 Crear la vista de la demo de biometría
    - Resultado booleano, etiqueta "Simulado" con dos botones de simulación, alternativa por PIN, estado de bloqueo, texto sobre el enclave seguro
    - _Requisitos: 3.3, 3.5, 3.6, 3.8, 3.9, 3.10_

- [x] 9. Demo de acelerómetro
  - [x] 9.1 Implementar `RealAccelerometerService` y `MockAccelerometerService`
    - `sensors_plus` con `SensorInterval` de 20/66/200 ms
    - Mock con valores simulados y arrastre
    - Cambio a mock ante `MissingPluginException`
    - _Requisitos: 4.1, 4.4, 4.6, 4.9, 15.3_

  - [x] 9.2 Implementar `AccelerometerBloc`
    - Eventos `AccelStarted`, `AccelRateChanged`, `AccelSampleReceived`, `AccelErrorReceived`, `AccelRetryRequested`, `AccelPaused`, `AccelResumed`, `AccelDragged`
    - `restartable()` para cambios de frecuencia, `UiRateLimiter` y frecuencia por defecto de 200 ms
    - _Requisitos: 4.1, 4.5, 4.7, 4.8, 4.9, 13.5, 13.6, 13.8_

  - [x] 9.3 Escribir pruebas de `AccelerometerBloc`
    - Una prueba por evento (éxito) y una de fallo tipado
    - **Validates: Requisitos 4.1–4.9, 16.1**

  - [x] 9.4 Crear la vista y el `Indicador_Acelerometro`
    - Valores X/Y/Z con dos decimales, selector de tres frecuencias, etiqueta "Simulado", reintento, indicador de suscripción, `Semantics` con anuncio máximo de 1 por segundo
    - _Requisitos: 4.2, 4.3, 4.4, 4.6, 4.7, 18.3_

- [x] 10. Demo de GPS con fallback
  - [x] 10.1 Implementar `RealGpsService`, `MockGpsService`, `HttpIpLocationService` y mock
    - `geolocator` con `LocationAccuracy`, tiempo máximo de 15 s y filtro de distancia
    - IP: una sola petición HTTPS, 10 s, sin datos sensibles y solo con consentimiento
    - Mock con coordenadas fijas
    - _Requisitos: 5.1, 5.2, 5.3, 5.5, 5.10, 5.11, 14.2, 14.3, 14.4, 15.3_

  - [x] 10.2 Implementar `GpsBloc`
    - Eventos `GpsStarted`, `GpsPositionRequested`, `GpsAccuracyChanged`, `GpsTrackingToggled`, `GpsDistanceFilterChanged`, `GpsCoordinatesRevealToggled`, `GpsIpConsentAnswered`
    - Coordenadas ocultas por defecto, precisión media inicial, filtro inicial de 10 m, cancelación de rastreo en 500 ms al desactivar y al cerrar la demo
    - _Requisitos: 5.1, 5.3, 5.4, 5.5, 5.6, 5.8, 5.9, 5.12, 5.13_

  - [x] 10.3 Escribir pruebas de `GpsBloc`
    - Una prueba por evento (éxito), una de fallo tipado, y coordenadas ocultas por defecto
    - **Validates: Requisitos 5.1–5.13, 16.1**

  - [x] 10.4 Crear la vista de GPS
    - Estado del servicio y permiso, selector de precisión, rastreo, aviso con botón de ajustes, aplicación del flujo de permisos (tarea 6.3) sin iniciar la obtención si el permiso está denegado, diálogo de consentimiento IP, etiqueta de ubicación aproximada o "Simulado", representación textual de la posición
    - _Requisitos: 5.1, 5.4, 5.7, 5.8, 5.10, 5.11, 5.12, 14.3, 14.4_

- [x] 11. Checkpoint - Verificar demos prioritarias
  - Asegurar que todas las pruebas pasan, consultar al usuario si surgen dudas.

- [x] 12. Inyección de dependencias y ciclo de vida
  - [x] 12.1 Implementar `HardwareRegistry` y `service_locator`
    - Registro en `get_it` de una implementación por servicio (incluidos los de las demos 14.x y 15.x) según `shouldUseMock`
    - Opción "forzar modo simulado" con cancelación de suscripciones, reset y re-registro en caliente
    - Manejo de errores globales (`FlutterError.onError`, `PlatformDispatcher.onError`) con `SecureLogger`
    - _Requisitos: 15.3, 15.4, 15.6, 15.9, 15.10, 13.9_

  - [x] 12.2 Implementar `LifecycleCoordinator` y `PausableSubscription`
    - Pausar al pasar a `paused` y reanudar solo las que estaban activas
    - Reportar fallos de reanudación por suscripción
    - _Requisitos: 13.1, 13.2, 13.3, 13.4, 13.8_

  - [x] 12.3 Escribir prueba de propiedad del ciclo de vida
    - **Property 24: Pausa y reanudación restauran las suscripciones activas**
    - **Validates: Requisitos 13.2, 13.3**

- [x] 13. Interfaz base de la aplicación
  - [x] 13.1 Implementar tema estándar y de alto contraste
    - `app_theme.dart` y `contrast.dart`
    - Tipografía mínima de 18 sp, contraste ≥ 4.5:1 estándar y ≥ 7:1 alto contraste, cambio en 500 ms conservado en la sesión, textos en español
    - _Requisitos: 17.8, 17.9, 17.10, 17.11, 18.5_

  - [x] 13.2 Escribir prueba de propiedad de contraste
    - **Property 29: Contraste de las paletas**
    - **Validates: Requisitos 17.9, 18.5**

  - [x] 13.3 Crear `DemoScaffold`
    - Etiqueta "Simulado", indicador de suscripción activa/inactiva, acceso al tema teórico, atajo Escape, liberación de recursos en `dispose`
    - _Requisitos: 2.7, 13.1, 13.8, 17.5, 17.6, 18.8_

  - [x] 13.4 Implementar `HomePage`, `HomeBloc`, `HardwareCard`, `app.dart`, rutas con `go_router` y `main.dart`
    - Registrar las rutas de todas las demos, la teoría y la depuración de permisos (requiere las vistas ya creadas)
    - 21 tarjetas con Biometría, Acelerómetro y GPS primero
    - Diseño compacto/amplio, interruptor "Forzar modo simulado", control de alto contraste, botón de teoría, botón "Borrar datos de la demo"
    - Actualización de disponibilidad y permiso en 1 s, tarjeta con error, mensaje para no soportado
    - _Requisitos: 1.1, 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 2.9, 15.10, 17.10_

  - [x] 13.5 Escribir pruebas de widget del Menu_Principal
    - Nombre, disponibilidad y permiso en cada tarjeta con ancho compacto y amplio
    - Orden y 21 tarjetas
    - **Validates: Requisitos 1.1, 1.2, 1.5, 1.8, 16.4**

- [x] 14. Demos restantes de hardware
  - [x] 14.1 Implementar la demo de cámara
    - Servicio real y mock, Bloc y vista
    - Vista previa, alternar cámara, foto, video con cronómetro y límite de 60 s, flash, zoom con `clampZoom`
    - Alternativa con `image_picker`, flujo de permisos (6.3), liberación del controlador
    - _Requisitos: 6.1–6.12, 14.7, 14.8_

  - [x] 14.2 Implementar demos de giroscopio, magnetómetro, barómetro, luz y proximidad
    - Servicios real y mock, Bloc y vista
    - Tres frecuencias con reinicio en 500 ms, brújula, hPa con un decimal
    - Luz y proximidad en Android con mock deslizante
    - _Requisitos: 7.1–7.8, 7.12, 13.5, 13.6_

  - [x] 14.3 Implementar demos de multi-touch y refresco de pantalla
    - Pestaña de refresco dentro de la tarjeta multi-touch para mantener las 21 tarjetas
    - _Requisitos: 7.9, 7.10, 7.11_

  - [x] 14.4 Implementar demos de conectividad (red, BLE, NFC)
    - Servicios real y mock, Bloc y vista
    - `connectivity_plus`/`network_info_plus` con "No disponible"
    - BLE con escaneo de 10 s, conexión con 15 s de límite, Bluetooth apagado
    - NFC con lectura y escritura NDEF, 30 s de límite y NFC desactivado
    - Flujo de permisos (6.3), logs con `SecureLogger` y cierre de sesiones al salir
    - _Requisitos: 8.1–8.17_

  - [x] 14.5 Implementar la demo de audio
    - Grabación con `record` (nivel en dB ≥ 5 veces por segundo, límite de 5 min), reproducción con `audioplayers`
    - Flujo de permisos (6.3)
    - Archivos solo en el directorio temporal y eliminados al cerrar
    - _Requisitos: 9.1–9.6, 9.12, 14.7, 14.8_

  - [x] 14.6 Implementar la demo de háptica
    - Tres botones de 48×48 dp, registro visual, `vibration` con duración y patrón configurables, mensaje "Háptica no disponible" y mock
    - _Requisitos: 9.7–9.11_

  - [x] 14.7 Implementar demos de batería, almacenamiento y periféricos de entrada
    - Batería con `battery_plus` y mock
    - Almacenamiento con `path_provider` (documentos/temporal) y almacenamiento en memoria en Web
    - Periféricos con teclas, modificadores, puntero, rueda y aviso a los 10 s en móvil
    - _Requisitos: 10.1–10.14_

  - [x] 14.8 Conectar el `LifecycleCoordinator` con las demos de sensores, GPS, cámara y audio
    - Registrar las suscripciones de cada Bloc como `PausableSubscription`
    - Mostrar mensaje e indicador inactivo si la reanudación falla
    - _Requisitos: 13.1, 13.2, 13.3, 13.4, 13.8_

  - [x] 14.9 Escribir pruebas de ejemplo de los Bloc de las demos restantes
    - Cámara, conectividad, audio, batería y almacenamiento con `mocktail`: camino exitoso y fallo tipado
    - Límites de tiempo y casos de error clave (cámara 60 s, audio 5 min, almacenamiento vacío o >1000 caracteres)
    - **Validates: Requisitos 6.6, 6.11, 8.8, 8.13, 9.5, 9.6, 10.5, 10.6**

- [x] 15. Integración nativa
  - [x] 15.1 Implementar el canal de información del dispositivo con Pigeon
    - `pigeons/device_info.dart` genera Dart, Kotlin y Swift
    - Implementación nativa, tiempo máximo de 2 s y mock ante `MissingPluginException`
    - _Requisitos: 11.1, 11.2, 11.5, 11.13_

  - [x] 15.2 Implementar el `EventChannel` `hardware/ticker`
    - Emisión cada 1 s en Kotlin (`Handler`) y Swift (`Timer`), `onCancel` detiene el temporizador en 500 ms y mock ante `MissingPluginException`
    - _Requisitos: 11.3, 11.4, 11.5_

  - [x] 15.3 Implementar el módulo FFI de Fibonacci
    - `native/ffi/fibonacci.c` y `fibonacci.h` con `uint64_t fib(int n)` iterativa
    - Carga con `DynamicLibrary` y importación condicional, implementación Dart equivalente
    - Medición de tiempos en µs, en Web solo Dart
    - _Requisitos: 11.6, 11.7, 11.8, 2.6_

  - [x] 15.4 Implementar la Vista_Nativa de Platform Views
    - `AndroidView` y `UiKitView` con `creationParams` `{color, text}`, actualización en 500 ms
    - Widget Flutter equivalente con "Simulado" en otras plataformas
    - _Requisitos: 11.9, 11.10, 11.11_

  - [x] 15.5 Escribir prueba de propiedad de ida y vuelta de `DeviceInfo`
    - **Property 19: Ida y vuelta de la información del dispositivo**
    - **Validates: Requisitos 11.1, 16.8**

  - [x] 15.6 Escribir prueba de propiedad de Fibonacci
    - **Property 20: Fibonacci coincide entre implementaciones y valida la entrada**
    - Incluir valores límite 0, 1 y 90
    - **Validates: Requisitos 11.6, 11.7, 16.9**

  - [x] 15.7 Crear las vistas de Platform Channels, FFI y Platform Views
    - Botón de reintento, validación de entrada 0–90, comparación de tiempos C vs Dart
    - Señalar los plugins federados con sus paquetes de plataforma
    - _Requisitos: 11.1–11.12_

- [x] 16. Sección teórica, depuración y borrado de datos
  - [x] 16.1 Implementar `TheoryPage` y su contenido
    - Ocho temas con resumen de 50–150 palabras, fragmento de 3–30 líneas y enlace a la demo
    - Tabla de seis buenas prácticas, resumen de GDPR/CCPA/BIPA/COPPA/Data Safety/App Privacy Details
    - Mensaje para demos no soportadas y conservación del estado al volver
    - _Requisitos: 11.12, 14.11, 17.1–17.7, 17.11_

  - [x] 16.2 Escribir prueba de propiedad del contenido teórico
    - **Property 28: Contenido de los temas teóricos**
    - **Validates: Requisitos 17.2**

  - [x] 16.3 Implementar `PermissionsDebugPage` y la acción "Borrar datos de la demo"
    - Lista de permisos con su estado actual
    - Borrado de archivos temporales y datos de todas las demos con `deletionReport`, confirmación, mensaje de borrado incompleto y reintento
    - _Requisitos: 12.12, 14.8, 14.9, 14.10_

- [x] 17. Accesibilidad y navegación por teclado
  - [x] 17.1 Aplicar semántica, foco y teclado en todas las pantallas
    - Etiquetas semánticas ≤ 80 caracteres, áreas táctiles ≥ 48×48 dp
    - Tab en orden visual, Enter en tarjeta, Escape para volver, indicador de foco con contraste ≥ 3:1
    - Aviso cuando una función no esté disponible
    - _Requisitos: 18.1, 18.2, 18.4, 18.6, 18.7, 18.8, 18.9, 18.11_

  - [x] 17.2 Escribir pruebas de widget de accesibilidad
    - Semántica de tarjetas, Enter, Escape y Tab
    - **Validates: Requisitos 18.1, 18.2, 18.6, 18.7, 18.8**

- [x] 18. Configuración de plataforma y pruebas transversales
  - [x] 18.1 Declarar permisos en plataformas
    - `AndroidManifest.xml` solo con permisos usados
    - `Info.plist` con cadenas de 1–200 caracteres para cámara, micrófono, ubicación en uso, Face ID, Bluetooth, NFC y movimiento
    - Entitlements y configuración de macOS/web necesarios
    - _Requisitos: 12.13, 12.14, 14.6, 14.12_

  - [x] 18.2 Crear infraestructura de pruebas de aislamiento y arquitectura
    - `HttpOverrides` que falla ante acceso a red y falla ante canales sin manejador
    - Prueba que escanea imports de `lib/domain` y `lib/presentation`
    - Prueba de arranque con 0 llamadas a `request`
    - Prueba de manifiestos y `Info.plist`
    - Prueba que verifica que `pubspec.yaml` no incluye dependencias de analítica ni publicidad
    - _Requisitos: 12.11, 12.13, 12.14, 14.12, 15.1, 15.2, 15.6, 16.10, 16.11, 16.12_

  - [x] 18.3 Crear flujo de CI para compilar las seis plataformas
    - Workflow que ejecuta `flutter analyze`, `flutter test` y `flutter build` para Android, iOS, Web, macOS, Windows y Linux
    - _Requisitos: 2.6, 18.10_

- [x] 19. Checkpoint final - Verificar todo el sistema
  - Asegurar que todas las pruebas pasan, consultar al usuario si surgen dudas.

## Notes

- Las tareas marcadas con `*` son opcionales (pruebas) y pueden omitirse para un MVP más rápido.
- Cada tarea referencia requisitos concretos para trazabilidad.
- Las propiedades se implementan con `glados`, con un mínimo de 100 iteraciones y el comentario `Feature: native-hardware-showcase-app, Property {n}: {texto}`.
- Pruebas de integración, hardware real, rendimiento (p95 < 16 ms, Requisito 13.7) y Platform Views reales se verifican manualmente o con `integration_test` fuera de este plan.
- La demo de refresco de pantalla se aloja en la tarjeta multi-touch para respetar las 21 tarjetas; el diseño indica confirmarlo con el usuario.
- Las tareas 15.1, 15.2 y 15.4 modifican los mismos archivos nativos (`MainActivity.kt`, `AppDelegate.swift`), por eso están en olas distintas.
- `13.4` (rutas) y `12.1` (registro DI) van tras las demos porque referencian todas sus vistas y servicios.

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1"] },
    { "id": 1, "tasks": ["1.2"] },
    { "id": 2, "tasks": ["2.1", "2.3", "2.5", "4.1", "4.3", "4.5", "5.1", "13.1"] },
    { "id": 3, "tasks": ["2.2", "2.4", "2.6", "3.1", "4.2", "4.4", "4.6", "6.1", "12.2", "13.2", "13.3"] },
    { "id": 4, "tasks": ["3.2", "6.2", "6.3", "8.1", "9.1", "10.1", "12.3"] },
    { "id": 5, "tasks": ["8.2", "8.3", "9.2", "10.2"] },
    { "id": 6, "tasks": ["8.4", "8.5", "9.3", "9.4", "10.3", "10.4"] },
    { "id": 7, "tasks": ["14.1", "14.2", "14.3", "14.4", "14.5", "14.6", "14.7", "15.1", "15.3", "16.1"] },
    { "id": 8, "tasks": ["14.8", "14.9", "15.2", "15.5", "15.6", "16.2", "16.3"] },
    { "id": 9, "tasks": ["12.1", "15.4"] },
    { "id": 10, "tasks": ["15.7"] },
    { "id": 11, "tasks": ["13.4"] },
    { "id": 12, "tasks": ["13.5", "17.1", "18.1"] },
    { "id": 13, "tasks": ["17.2", "18.2", "18.3"] }
  ]
}
```
