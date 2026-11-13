# Documento de Diseño

## Overview

Native Hardware Showcase App es una aplicación Flutter (Android, iOS, Web, macOS, Windows y Linux) que sirve como demostración en vivo de la presentación "Manejo de Componentes de Hardware Nativo con Flutter". Expone un menú con 21 tarjetas de hardware, una sección teórica alineada con las diapositivas y demos prioritarias de Biometría, Acelerómetro y GPS con fallback multiplataforma.

### Estado actual del proyecto

- Paquete `hardware` (Dart SDK `^3.9.2`), con `lib/main.dart` que solo contiene el "Hello World" de plantilla.
- `pubspec.yaml` solo depende de `flutter` y `flutter_lints`. Hay que añadir todas las dependencias del diseño.
- Existen carpetas de plataforma `android/` e `ios/`. Faltan `web/`, `macos/`, `windows/` y `linux/`, que se generan con `flutter create --platforms=web,macos,windows,linux .`.
- Android usa Kotlin (`com.example.hardware`), lo que sirve para el `MethodChannel` y el `EventChannel` propios.

### Decisiones de diseño y justificación

| Decisión | Justificación |
|---|---|
| Clean Architecture con capas `domain`, `data`, `presentation` | Requisito 15: las interfaces de hardware viven en dominio y se sustituyen por mocks sin tocar la lógica. |
| Organización por features dentro de cada capa | Cada demo es independiente y se puede probar y registrar por separado. |
| `fpdart` (`Either<Failure, T>`) como tipo de resultado | Requisito 15.7: ningún servicio propaga excepciones a presentación. |
| `flutter_bloc` + `equatable` para el estado | Requisito 15.5: eventos y estados inmutables. |
| `get_it` con registro manual y recarga por modo simulado | Requisito 15.4 y 15.10: se reemplazan las implementaciones en caliente. |
| `go_router` para navegación | Soporta rutas declarativas, deep links a demos y retorno con Escape. |
| Importaciones condicionales (`dart.library.io`, `dart.library.js_interop`) | Requisito 2.6: el código de `dart:io` no se compila en Web. |
| Funciones puras para reglas de negocio (limitador, brújula, validadores, resolución de disponibilidad) | Permiten pruebas basadas en propiedades sin hardware. |
| Intervalo de muestreo por defecto: `SensorInterval.normalInterval` (200 ms) | Requisitos 4.1 y 13.5: la opción de menor tasa de muestras. |
| Pigeon solo para el canal de información del dispositivo | Requisito 11.13: una definición única genera Dart, Kotlin y Swift. El EventChannel se mantiene manual para mostrar la API cruda. |

### Dependencias propuestas

Las versiones se fijan al ejecutar `flutter pub add` y se verifican contra pub.dev en la implementación.

- Estado, DI y utilidades: `flutter_bloc`, `bloc_concurrency`, `equatable`, `get_it`, `fpdart`, `go_router`.
- Hardware: `local_auth`, `sensors_plus`, `geolocator`, `camera`, `image_picker`, `connectivity_plus`, `network_info_plus`, `flutter_blue_plus`, `nfc_manager`, `record`, `audioplayers`, `vibration`, `battery_plus`, `path_provider`, `permission_handler`, `http`, `ffi`.
- Desarrollo: `bloc_test`, `mocktail`, `glados` (pruebas basadas en propiedades), `pigeon`, `ffigen`, `flutter_lints`.

`glados` se elige como librería de PBT para Dart porque se integra con `flutter_test` y permite generadores personalizados. No se implementa PBT desde cero.

## Architecture

### Capas y dirección de dependencias

```mermaid
graph TD
    P[presentation: páginas, widgets, Bloc] --> D[domain: entidades, interfaces, fallos, reglas puras]
    DA[data: implementaciones reales y mock, DTOs, mappers] --> D
    P -. resuelve vía get_it .-> DI[core/di]
    DI --> DA
    DI --> D
```

- `domain` no importa Flutter, plugins, `data` ni `presentation` (Requisito 15.1, 15.2). Solo importa `fpdart` y `equatable`.
- `data` importa `domain` y los plugins. Ofrece exactamente una `Real` y una `Mock` por servicio (Requisito 15.3).
- `presentation` importa solo `domain` (Requisito 15.6). Los Bloc reciben interfaces por constructor.
- `core/di` es la única raíz de composición y conoce las tres capas.

### Estructura de carpetas

```
lib/
  main.dart
  app.dart
  core/
    di/                 service_locator.dart, hardware_registry.dart
    platform/           platform_selector.dart, support_matrix.dart
    logging/            secure_logger.dart
    rate/               ui_rate_limiter.dart
    theme/              app_theme.dart, contrast.dart
  domain/
    failures/           hardware_failure.dart
    entities/           component_id.dart, availability.dart, permission_state.dart, ...
    services/           biometric_service.dart, accelerometer_service.dart, ... (interfaces)
    rules/              compass.dart, validators.dart, recording_limit.dart, ...
  data/
    biometrics/         real_biometric_service.dart, mock_biometric_service.dart
    sensors/ gps/ camera/ connectivity/ audio/ haptics/ system/ native/ permissions/
    _conditional/       *_stub.dart, *_io.dart, *_web.dart
  presentation/
    home/ theory/ debug_permissions/
    demos/<feature>/    bloc/, view/, widgets/
native/
  ffi/fibonacci.c, fibonacci.h
pigeons/device_info.dart
```

### Selección de implementación (Requisitos 2, 15.4, 15.9, 15.10)

```mermaid
sequenceDiagram
    participant App as main()
    participant Sel as PlatformSelector
    participant Res as AvailabilityResolver
    participant Reg as HardwareRegistry
    participant GI as GetIt
    App->>Sel: current()
    App->>Res: resolveAll(platform, probes) (timeout 3 s por componente)
    Res-->>App: Map<ComponentId, Availability>
    App->>Reg: build(availability, forceMock)
    Reg->>GI: registerSingleton por servicio (Real o Mock)
    Note over Reg,GI: Al activar "forzar simulado": cancelar suscripciones, reset y re-registrar
```

La regla de selección es una función pura: `useMock = forceMock || availability == simulated`.

### Flujo de permisos Just-In-Time (Requisito 12)

```mermaid
stateDiagram-v2
    [*] --> Consultar: abrir demo
    Consultar --> Iniciar: concedido / no requerido
    Consultar --> Justificar: otro estado
    Justificar --> Menu: rechaza (sin solicitar)
    Justificar --> Solicitar: acepta
    Solicitar --> Iniciar: concedido
    Solicitar --> Denegado: denegado (ofrece reintentar)
    Solicitar --> Permanente: denegado permanentemente (ofrece ajustes)
    Solicitar --> Restringido: restringido / limitado (aviso)
    Permanente --> Consultar: vuelve a primer plano
```

Al arrancar no se hace ninguna solicitud (Requisito 12.11). Las consultas de estado sí son lícitas porque no muestran diálogos del sistema.

### Ciclo de vida (Requisito 13)

Un `LifecycleCoordinator` escucha `AppLifecycleListener`. Mantiene un registro de `PausableSubscription` (envoltorio sobre `StreamSubscription` con nombre y estado `activa`). En `paused` pausa las activas y guarda su identificador. En `resumed` reanuda solo las guardadas, con reporte de fallo individual.

## Components and Interfaces

### Resultado y fallos

```dart
typedef Result<T> = Either<HardwareFailure, T>;

sealed class HardwareFailure extends Equatable {
  const HardwareFailure(this.message);
  final String message;
}
final class PermissionFailure extends HardwareFailure { ... }
final class UnsupportedFailure extends HardwareFailure { ... }  // MissingPluginException, sin sensor
final class TimeoutFailure extends HardwareFailure { ... }
final class CancelledFailure extends HardwareFailure { ... }
final class LockedOutFailure extends HardwareFailure { const LockedOutFailure(super.message, {required this.permanent}); final bool permanent; }
final class NotEnrolledFailure extends HardwareFailure { ... }
final class DeviceBusyFailure extends HardwareFailure { ... }
final class IoFailure extends HardwareFailure { ... }
final class UnknownFailure extends HardwareFailure { ... }
```

Todas las implementaciones `Real` envuelven sus llamadas con `guard<T>(Future<T> Function() body)` y `guardStream<T>(Stream<T>)`, que traducen cualquier excepción en un `HardwareFailure` (Requisitos 2.8, 13.9, 15.8).

### Interfaces de dominio (Servicio_Hardware)

```dart
abstract interface class BiometricService {
  Future<Result<BiometricCapability>> queryCapability();
  Future<Result<bool>> authenticate({required String reason, bool biometricOnly = true});
}

abstract interface class AccelerometerService {
  Stream<Result<AccelSample>> watch(SamplingRate rate);
}

abstract interface class GpsService {
  Future<Result<LocationServiceStatus>> status();
  Future<Result<GeoPosition>> currentPosition(AccuracyLevel accuracy);
  Stream<Result<GeoPosition>> track({required AccuracyLevel accuracy, required int distanceFilterMeters});
  Future<Result<void>> openLocationSettings();
}

abstract interface class IpLocationService {
  Future<Result<GeoPosition>> approximate({required bool userConsented});
}

abstract interface class PermissionGateway {
  Future<PermissionState> status(AppPermission p);
  Future<PermissionState> request(AppPermission p);
  Future<Result<void>> openSettings();
}
```

El resto de servicios sigue el mismo patrón: `CameraService`, `GyroscopeService`, `MagnetometerService`, `BarometerService`, `LightSensorService`, `ProximityService`, `NetworkService`, `BleService`, `NfcService`, `AudioRecorderService`, `AudioPlayerService`, `HapticsService`, `BatteryService`, `StorageService`, `DeviceInfoChannel`, `NativeTickerChannel`, `FibonacciService`.

### Matriz de soporte y selector de plataforma

```dart
enum AppPlatform { android, ios, web, macos, windows, linux }
AppPlatform currentPlatform({required bool isWeb, required TargetPlatform target});
```

`SupportMatrix` es un `const Map<ComponentId, Map<AppPlatform, Availability>>` con las 21×6 celdas. Para pruebas, `currentPlatform` recibe los parámetros explícitos (no lee `kIsWeb` directamente).

### AvailabilityResolver

```dart
enum ProbeOutcome { ok, noHardware, threw, timedOut }

Availability resolve({
  required Availability matrixValue,
  required ProbeOutcome probe,
  required bool hasMock,
});
```

Reglas: si `matrixValue == unsupported` se mantiene salvo que haya mock (entonces `simulated`). Si la sonda es `noHardware`, `threw` o `timedOut`, el resultado es `simulated` si hay mock y `unsupported` si no. Cada componente se resuelve en su propio `Future` con `timeout(3 s)`, así que el fallo de uno no afecta a los demás (Requisito 2.4). Un `Future.wait` con `eagerError: false` cubre el límite global de 3 segundos.

### Reglas puras de dominio

| Función | Entrada → salida | Requisitos |
|---|---|---|
| `shouldUseMock(avail, forceMock)` | → `bool` | 15.4, 15.9, 15.10 |
| `canOpenDemo(avail)` | → `bool` | 1.3, 1.4, 17.4 |
| `cardLabel(card)` | → `String` con nombre, disponibilidad y permiso | 1.2, 18.2 |
| `layoutFor(width)` | → `compact` si `< 600`, `wide` en otro caso | 1.8 |
| `formatAxis(double)` | → texto con 2 decimales | 4.2, 7.3 |
| `indicatorOffset(x, y, range, radius)` | → `Offset` proporcional y limitado | 4.3 |
| `compassDegrees(x, y)` | → entero 0–359 | 7.4 |
| `reducePointers(state, event)` | → nuevo estado de punteros y gesto | 7.9, 7.10 |
| `refreshRateHz(frameDurations)` | → `double` | 7.11 |
| `normalizeDb(double)` | → valor en `[-160, 0]` con 1 decimal | 9.1 |
| `normalizeBattery(int)` | → entero en `[0, 100]` | 10.1 |
| `shouldStopRecording(elapsed, limit)` | → `bool` | 6.6, 9.6 |
| `clampZoom(v, min, max)` | → `double` | 6.8 |
| `validateLength(text, min, max)` | → `bool` | 8.12, 10.4, 10.5 |
| `validateFibInput(String)` | → `Either<Failure,int>` (0–90) | 11.6, 11.7 |
| `validateCoordinates(lat, lon)` | → `bool` | 5.2 |
| `clampDistanceFilter(m)` | → entero 0–1000 | 5.5 |
| `permissionFlow(state, userAccepts, osResponse)` | → `PermissionFlowOutcome` con acciones y conteo de solicitudes | 12.2–12.8, 12.15 |
| `ipFallbackDecision(consent, networkResult)` | → fuente (`ip`/`mock`) y nº de peticiones | 5.10, 5.11, 14.3, 14.4 |
| `deletionReport(results)` | → `complete` / `incomplete` | 14.9, 14.10 |

### UiRateLimiter (Requisitos 13.6, 16.5)

```dart
class UiRateLimiter<T> {
  UiRateLimiter({this.maxPerSecond = 30});
  /// Devuelve las muestras a emitir. Las demás se descartan o se agrupan conservando el orden.
  List<Timestamped<T>> accept(List<Timestamped<T>> samples);
}
```

Implementación: intervalo mínimo de `1000 / 30` ms entre emisiones y conservación del orden de llegada. Es determinista y no depende del reloj real (recibe marcas de tiempo).

### SecureLogger (Requisitos 8.17, 14.1)

`SecureLogger.mask(String message, Iterable<SensitiveValue> values)` reemplaza cada ocurrencia exacta del valor sensible (y sus variantes de mayúsculas/minúsculas) por `***`. Además aplica patrones para IPv4/IPv6, coordenadas decimales, SSID etiquetados y MAC. Los servicios pasan los valores concretos que manejan para que el enmascaramiento no dependa solo de patrones.

### Bloc por demo

Cada demo tiene su Bloc con eventos y estados `Equatable` inmutables. Los tres prioritarios:

- `BiometricBloc`: eventos `BiometricStarted`, `BiometricAuthRequested`, `BiometricSimulatedResult(bool)`. Estados: `Loading`, `Ready(capability, lockout?)`, `Authenticating`, `Result(success, message?)`, `Failure(failure)`.
- `AccelerometerBloc`: eventos `AccelStarted`, `AccelRateChanged(rate)`, `AccelSampleReceived`, `AccelErrorReceived`, `AccelRetryRequested`, `AccelPaused`, `AccelResumed`, `AccelDragged(offset)`. Estado con `lastSample`, `rate`, `subscriptionActive`, `isMock`, `error?`.
- `GpsBloc`: eventos `GpsStarted`, `GpsPositionRequested`, `GpsAccuracyChanged`, `GpsTrackingToggled`, `GpsDistanceFilterChanged`, `GpsCoordinatesRevealToggled`, `GpsIpConsentAnswered`. Estado con `coordinatesVisible = false` por defecto.

Los eventos de muestras usan `bloc_concurrency` (`restartable()` para cambios de frecuencia, `sequential()` para muestras).

### Interfaz de usuario

- `HomePage`: `GridView` adaptativo (columnas según `layoutFor`). Cada `HardwareCard` usa `Semantics(label: cardLabel(...))`, `FocusableActionDetector` para Tab/Enter y `ConstrainedBox` de 48×48 mínimo. Orden: Biometría, Acelerómetro, GPS y luego el resto. Incluye interruptor "Forzar modo simulado", botón de teoría y botón "Borrar datos de la demo".
- `DemoScaffold`: envoltorio común con etiqueta "Simulado", indicador de suscripción activa/inactiva, enlace al tema teórico y atajo Escape.
- `TheoryPage`: ocho temas con resumen (50–150 palabras), fragmento (3–30 líneas) y enlace a la demo; tabla de buenas prácticas; resumen de normativas.
- `PermissionsDebugPage`: lista de permisos con su estado actual.
- Tema estándar y de alto contraste (7:1), tipografía mínima de 18 sp en demos y teoría, textos en español.

### Integración nativa

- **MethodChannel / Pigeon**: `pigeons/device_info.dart` define `DeviceInfoApi.getDeviceInfo()` que devuelve `DeviceInfoDto(model, osVersion, manufacturer)`. Se genera código Dart, Kotlin (`android/.../hardware/`) y Swift (`ios/Runner/`). Tiempo máximo de 2 s en Dart con `.timeout`.
- **EventChannel**: `hardware/ticker` emite un contador cada 1 s. En Kotlin, un `Handler` con `postDelayed`; en Swift, un `Timer`. `onCancel` detiene el temporizador de inmediato.
- **FFI**: `native/ffi/fibonacci.c` implementa `uint64_t fib(int n)` iterativa. `fib(90) = 2 880 067 194 370 816 120` cabe en `uint64` sin signo (y en `int64`, máx. 9.2e18). En Dart se carga con `DynamicLibrary` mediante importación condicional; en Web se usa solo la versión Dart.
- **Platform Views**: `AndroidView` (Hybrid Composition) y `UiKitView` con `creationParams` `{color, text}` y un canal para actualizaciones. Alternativa Flutter en otras plataformas.

## Data Models

### Entidades de dominio

```dart
enum ComponentId { camera, biometrics, gps, accelerometer, gyroscope, magnetometer, barometer,
  connectivity, ble, nfc, audio, haptics, lightSensor, proximity, multiTouch, battery,
  storage, inputPeripherals, platformChannels, ffi, platformViews }  // 21 + pantalla (refresco) dentro de multiTouch

enum Availability { available, simulated, unsupported }
enum PermissionState { granted, denied, permanentlyDenied, restricted, limited, notRequired }
enum SamplingRate { game(20), ui(66), normal(200) }   // milisegundos
enum AccuracyLevel { low, medium, high }
```

Nota: el Requisito 7.11 pide una demo de refresco de pantalla y la lista del Requisito 1.1 tiene exactamente 21 componentes. La demo de refresco se aloja dentro de la tarjeta "multi-touch" como segunda pestaña, para respetar los 21. Esta decisión debe confirmarse con el usuario.

```dart
class AccelSample extends Equatable { final double x, y, z; final DateTime at; }
class GeoPosition extends Equatable {
  final double latitude, longitude, altitude, speed, accuracy;
  final PositionSource source;  // gps | ip | mock
}
class BiometricCapability extends Equatable { final bool supported; final Set<BiometricKind> enrolled; }
class DeviceInfo extends Equatable {
  final String model, osVersion, manufacturer;
  Map<String, String> toMap();
  factory DeviceInfo.fromMap(Map<String, Object?> map);
}
class HardwareCardModel extends Equatable { final ComponentId id; final String name; final Availability availability; final PermissionState permission; final String? error; }
class PointerState extends Equatable { final int active; final GestureKind? lastGesture; }
class TheoryTopic { final String id, title, summary, codeSnippet; final ComponentId relatedDemo; }
class SensitiveValue { final String raw; }
```

### Matriz de soporte (resumen)

| Componente | Android | iOS | Web | macOS | Windows | Linux |
|---|---|---|---|---|---|---|
| Biometría | disponible | disponible | simulado | disponible | disponible | simulado |
| Acelerómetro, giroscopio, magnetómetro | disponible | disponible | simulado | simulado | simulado | simulado |
| Barómetro | disponible | disponible | simulado | simulado | simulado | simulado |
| GPS | disponible | disponible | disponible | disponible | disponible | simulado (fallback IP) |
| Cámara | disponible | disponible | disponible | disponible | simulado (image_picker) | simulado (image_picker) |
| BLE | disponible | disponible | no soportado | disponible | disponible | disponible |
| NFC | disponible | disponible | no soportado | no soportado | no soportado | no soportado |
| Luz, proximidad | disponible | simulado | simulado | simulado | simulado | simulado |
| Batería | disponible | disponible | simulado | disponible | disponible | disponible |
| Almacenamiento | disponible | disponible | simulado | disponible | disponible | disponible |
| FFI | disponible | disponible | simulado | disponible | disponible | disponible |
| Platform Views | disponible | disponible | simulado | simulado | simulado | simulado |

La matriz completa por componente se codifica en `support_matrix.dart` y se valida con un test exhaustivo (Requisito 16.3). Los valores exactos son un punto de partida que se ajusta durante la implementación según el comportamiento real de cada plugin.

### Serialización para el canal

`DeviceInfo.toMap()` produce `{'model': ..., 'osVersion': ..., 'manufacturer': ...}`. `fromMap` valida que las tres claves existan y sean cadenas no vacías; si no, devuelve un `UnknownFailure` en la capa de datos.

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

Reflexión de propiedades: se consolidaron las reglas de navegación de tarjeta y teoría (1.3, 1.4, 17.4) en una sola propiedad; las propiedades de la etiqueta de tarjeta (1.2, 18.2) se fusionaron; los validadores de longitud (8.12, 10.4, 10.5) comparten una propiedad; los límites de grabación (6.6, 9.6) comparten una propiedad; la ida y vuelta del dispositivo (11.1, 16.8) es una sola propiedad; y la propiedad de la FFI (11.6, 16.9) incluye la recurrencia y la coincidencia entre implementaciones.

### Property 1: La etiqueta de la tarjeta contiene nombre, disponibilidad y permiso

*For any* componente, Estado_Disponibilidad y Estado_Permiso, la etiqueta generada para la tarjeta (texto visible y etiqueta semántica) contiene el nombre del componente, el texto de la disponibilidad y el texto del permiso, y su longitud no excede 80 caracteres.

**Validates: Requirements 1.2, 18.1, 18.2**

### Property 2: La apertura de una demo depende solo de la disponibilidad

*For any* componente y Estado_Permiso, `canOpenDemo` es verdadero si y solo si el Estado_Disponibilidad es disponible o simulado; en caso contrario se devuelve un motivo no vacío y no se abre ninguna demo.

**Validates: Requirements 1.3, 1.4, 17.4**

### Property 3: La distribución depende del ancho

*For any* ancho de pantalla no negativo, `layoutFor` devuelve compacta si y solo si el ancho es menor que 600 dp, y amplia en caso contrario.

**Validates: Requirements 1.8**

### Property 4: Resolución de disponibilidad con respaldo

*For any* valor de la matriz, resultado de sonda (ok, sin hardware, excepción, tiempo agotado) y existencia de mock, el resultado cumple: si la sonda no es `ok` o la matriz indica no soportado, se obtiene `simulated` cuando hay mock y `unsupported` cuando no lo hay; en los demás casos se conserva el valor de la matriz. Además, el resultado de un componente no depende de los de otros componentes.

**Validates: Requirements 2.3, 2.4, 2.5**

### Property 5: Selección de implementación

*For any* Estado_Disponibilidad y valor de "forzar modo simulado", `shouldUseMock` es verdadero si y solo si la disponibilidad es simulado o el modo forzado está activo.

**Validates: Requirements 15.4, 15.9, 15.10**

### Property 6: Los servicios no propagan excepciones

*For any* excepción lanzada por un plugin (incluida `MissingPluginException`), `guard` devuelve un `Left` con un `HardwareFailure` tipado, nunca lanza, y `MissingPluginException` se traduce a `UnsupportedFailure`.

**Validates: Requirements 2.8, 13.9, 15.7, 15.8**

### Property 7: Mapeo de errores de biometría a fallos tipados

*For any* código de error de `local_auth`, el mapeo produce un fallo de dominio del conjunto cerrado de biometría, y el resultado de `authenticate` solo expone un `bool` o un fallo, sin datos biométricos.

**Validates: Requirements 3.4, 3.5, 3.6, 3.7, 14.5**

### Property 8: Formato de ejes con dos decimales

*For any* valor `double` finito, `formatAxis` produce una cadena con exactamente dos decimales cuyo valor numérico difiere del original en menos de 0.005 (o 0.0051 por redondeo de punto flotante).

**Validates: Requirements 4.2, 7.3**

### Property 9: El desplazamiento del indicador es proporcional y limitado

*For any* valores de ejes X e Y, el desplazamiento del indicador queda dentro del área del indicador, es no decreciente respecto de cada eje y, cuando el valor excede el rango representable, es igual al borde.

**Validates: Requirements 4.3**

### Property 10: Validación de coordenadas y filtro de distancia

*For any* par `(lat, lon)`, `validateCoordinates` es verdadero si y solo si `-90 ≤ lat ≤ 90` y `-180 ≤ lon ≤ 180`; y *for any* entero, `clampDistanceFilter` devuelve un valor en `[0, 1000]` que coincide con la entrada cuando esta ya estaba en el rango.

**Validates: Requirements 5.2, 5.5**

### Property 11: El fallback por IP exige consentimiento

*For any* valor de consentimiento y resultado de red, si no hay consentimiento se realizan 0 peticiones y la fuente es `mock`; si hay consentimiento se realiza exactamente 1 petición, y la fuente es `ip` solo cuando la red responde a tiempo, y `mock` en caso contrario. La petición nunca incluye coordenadas ni identificadores.

**Validates: Requirements 5.10, 5.11, 14.3, 14.4**

### Property 12: Límite de duración de grabación

*For any* duración transcurrida y límite (60 s para video, 300 s para audio), `shouldStopRecording` es verdadero si y solo si la duración es mayor o igual al límite.

**Validates: Requirements 6.6, 9.6**

### Property 13: El zoom se mantiene en el rango de la cámara

*For any* valor solicitado y rango `[min, max]` con `min ≤ max`, `clampZoom` devuelve un valor en `[min, max]` que coincide con la entrada cuando estaba dentro del rango.

**Validates: Requirements 6.8**

### Property 14: La orientación de la brújula está en 0–359

*For any* par `(x, y)` finito, `compassDegrees` devuelve un entero entre 0 y 359.

**Validates: Requirements 7.4**

### Property 15: El contador de punteros nunca es negativo

*For any* secuencia de eventos de puntero (down, move, up, cancel), el contador de punteros activos nunca es negativo, es igual a downs menos ups/cancels cuando cada up corresponde a un down previo, es 0 cuando se han retirado todos, y el último gesto se conserva.

**Validates: Requirements 7.9, 7.10**

### Property 16: Tasa de refresco a partir de duraciones de fotograma

*For any* duración de fotograma constante `d > 0` ms, `refreshRateHz` devuelve un valor igual a `1000 / d` con tolerancia de redondeo.

**Validates: Requirements 7.11**

### Property 17: Validadores de longitud

*For any* cadena y rango `[min, max]`, `validateLength` es verdadero si y solo si `min ≤ longitud ≤ max`; aplica a NFC (1–500) y almacenamiento (1–1000).

**Validates: Requirements 8.12, 10.4, 10.5**

### Property 18: Normalización de nivel de audio y de batería

*For any* `double` finito, `normalizeDb` devuelve un valor en `[-160, 0]` con un decimal; y *for any* entero, `normalizeBattery` devuelve un entero en `[0, 100]`; ambos conservan los valores que ya estaban en rango.

**Validates: Requirements 9.1, 10.1**

### Property 19: Ida y vuelta de la información del dispositivo

*For any* `DeviceInfo` con campos no vacíos, `DeviceInfo.fromMap(info.toMap())` es igual a `info`.

**Validates: Requirements 11.1, 16.8**

### Property 20: Fibonacci coincide entre implementaciones y valida la entrada

*For any* `n` entre 0 y 90, la implementación en Dart cumple `fib(0)=0`, `fib(1)=1`, `fib(n)=fib(n-1)+fib(n-2)` y, cuando la biblioteca nativa está disponible en el host, coincide con la función C; *for any* entrada que no sea un entero en `[0, 90]`, `validateFibInput` devuelve un fallo sin invocar ninguna implementación.

**Validates: Requirements 11.6, 11.7, 16.9**

### Property 21: El mapeo de estados de permiso es total e inyectivo

*For any* valor de estado de permiso del plugin, el mapeo al `PermissionState` del dominio está definido, y *for any* par de valores de dominio distintos, sus etiquetas de texto son distintas.

**Validates: Requirements 12.1, 16.7**

### Property 22: Decisión del flujo de permisos

*For any* estado de permiso inicial, decisión del usuario sobre el diálogo y respuesta del sistema, el flujo cumple: muestra el diálogo si y solo si el estado no es concedido ni no requerido; solicita al sistema exactamente 0 veces si el usuario rechaza o no hay diálogo, y exactamente 1 vez si acepta; ofrece reintentar si el resultado es denegado, ofrece abrir ajustes (y oculta reintentar) si es denegado permanentemente, y muestra aviso si es restringido o limitado.

**Validates: Requirements 12.2, 12.3, 12.4, 12.5, 12.6, 12.7, 12.8**

### Property 23: Plataformas web y de escritorio devuelven "no requerido"

*For any* permiso no gestionado por `permission_handler` en Web o escritorio, `PermissionGateway` devuelve `notRequired` y el flujo omite el diálogo de justificación.

**Validates: Requirements 12.15**

### Property 24: Pausa y reanudación restauran las suscripciones activas

*For any* conjunto de suscripciones con estados activos o inactivos, pausar y luego reanudar deja activas exactamente las que lo estaban antes de la pausa, y las inactivas siguen inactivas.

**Validates: Requirements 13.2, 13.3**

### Property 25: Limitación de frecuencia de la interfaz

*For any* secuencia de muestras con marcas de tiempo no decrecientes, `UiRateLimiter` emite como máximo 30 muestras en cualquier ventana de 1 segundo y las muestras emitidas conservan el orden temporal de la entrada.

**Validates: Requirements 13.6, 16.5**

### Property 26: El registro seguro no filtra datos sensibles

*For any* valor sensible no vacío (coordenadas, SSID, IP, id de dispositivo, contenido NFC) incrustado en cualquier mensaje, la salida de `SecureLogger.mask` no contiene el valor original como subcadena.

**Validates: Requirements 8.17, 14.1, 16.6**

### Property 27: El informe de borrado refleja los fallos

*For any* conjunto de archivos con resultados de borrado aleatorios, `deletionReport` es `incomplete` si y solo si al menos un borrado falló, e intenta borrar todos los archivos aunque alguno falle.

**Validates: Requirements 14.8, 14.9, 14.10**

### Property 28: Contenido de los temas teóricos

*For any* tema de la `TheoryPage`, el resumen tiene entre 50 y 150 palabras, el fragmento de código tiene entre 3 y 30 líneas y el enlace apunta a un `ComponentId` existente.

**Validates: Requirements 17.2**

### Property 29: Contraste de las paletas

*For any* par texto/fondo declarado en el tema estándar, la relación de contraste es al menos 4.5:1, y *for any* par del tema de alto contraste, al menos 7:1.

**Validates: Requirements 17.9, 18.5**

## Error Handling

| Origen | Tratamiento | Requisitos |
|---|---|---|
| Excepción de plugin | `guard` la traduce a `HardwareFailure`; el Bloc emite un estado de fallo y la demo muestra un mensaje con botón de reintento. | 13.9, 15.8 |
| `MissingPluginException` | `UnsupportedFailure`; el servicio cambia a mock, la demo muestra "Simulado" y no se cierra. | 2.8, 4.9, 11.5 |
| Tiempo agotado (disponibilidad, GPS 15 s, canal 2 s, IP 10 s, BLE 15 s, NFC 30 s) | `TimeoutFailure`; se conserva el último dato mostrado y se ofrece reintentar. | 2.4, 5.3, 8.8, 8.13, 11.2 |
| Permiso denegado / permanente / restringido | Flujo de permisos (Property 22); la demo sigue abierta con acciones adecuadas. | 12.6–12.9 |
| Stream con error | Se conserva la última muestra, se marca la suscripción como inactiva y se ofrece reintento. | 4.7, 5.9, 7.12 |
| Reanudación fallida tras `resumed` | Mensaje con el motivo; indicador inactivo; resto de la UI intacto. | 13.4 |
| Cálculo de tarjeta fallido | La tarjeta aparece como no soportada con el error; las demás no se ven afectadas. | 1.9 |
| Borrado incompleto | Mensaje de borrado incompleto y opción de reintentar. | 14.10 |
| Error no capturado | `FlutterError.onError` y `PlatformDispatcher.onError` registran con `SecureLogger` y evitan el cierre. | 13.9 |
| Función de accesibilidad no disponible | Todas las acciones siguen operables por toque y se muestra un aviso. | 18.11 |

Los mensajes de usuario se redactan en español. Los registros pasan siempre por `SecureLogger`.

## Testing Strategy

### Enfoque dual

- **Pruebas unitarias y de widget** (`flutter_test`, `bloc_test`, `mocktail`): ejemplos concretos, casos límite e integración entre componentes.
- **Pruebas basadas en propiedades** (`glados`): una prueba por cada propiedad de la sección anterior, con generadores propios para `DeviceInfo`, secuencias de eventos de puntero, secuencias de marcas de tiempo y combinaciones de disponibilidad, permiso y plataforma.

### Configuración de las pruebas de propiedades

- Mínimo 100 iteraciones por propiedad (`Glados(..., ExploreConfig(numRuns: 100))`).
- Cada propiedad se implementa con una única prueba.
- Etiqueta en un comentario: `Feature: native-hardware-showcase-app, Property {n}: {texto}`.
- No se implementa PBT desde cero.

### Pruebas de ejemplo

- Blocs de Biometría, Acelerómetro y GPS con `bloc_test` y `mocktail`: al menos una prueba por evento (camino exitoso) y una de fallo tipado (Requisito 16.1).
- `PermissionGateway` para concedido, denegado y denegado permanentemente (Requisito 16.2).
- `SupportMatrix`: prueba exhaustiva de las 21 × 6 celdas y del `PlatformSelector` (Requisito 16.3).
- Widget del `HomePage` con ancho compacto y amplio: nombre, disponibilidad, permiso, orden y 21 tarjetas (Requisitos 1.1, 1.5, 16.4).
- Navegación: Enter en tarjeta enfocada, Escape en demo, Tab en orden visual (Requisito 18.6–18.8).
- Constantes: `SamplingRate` 20/66/200 ms, ocho temas teóricos, seis prácticas en la tabla, tres botones de háptica de 48×48.
- Coordenadas ocultas por defecto en `GpsBloc` (Requisito 5.12).

### Pruebas de humo y estructura

- Test de arquitectura que escanea los imports de `lib/domain` y falla si aparecen `package:flutter`, plugins, `data` o `presentation` (Requisitos 15.1, 15.2, 15.6).
- Test de arranque con `PermissionGateway` falso que verifica 0 llamadas a `request` (Requisito 12.11).
- Script que comprueba `AndroidManifest.xml` e `Info.plist` (Requisitos 12.13, 12.14).
- CI con `flutter build` para las seis plataformas (Requisitos 2.6, 18.10).

### Aislamiento de hardware y red (Requisito 16.10, 16.11)

Las pruebas usan solo mocks y dobles. Se registra un `HttpOverrides` global en `setUpAll` que lanza `StateError('Acceso a red no permitido en pruebas')`, y se usa `TestDefaultBinaryMessengerBinding` para fallar ante canales sin manejador. El conjunto completo debe terminar en menos de 5 minutos (Requisito 16.12).

### Pruebas de integración y verificación manual

No son apropiadas para PBT: cámara, BLE, NFC, sensores reales, canales nativos Kotlin/Swift, Platform Views y rendimiento (p95 < 16 ms en dispositivos de gama media). Se cubren con `integration_test` y perfilado en modo `profile` con DevTools, además de una lista de verificación manual para la presentación.

### Cobertura por categoría

| Categoría | Estrategia |
|---|---|
| Lógica pura y reglas | Propiedades 1–5, 8–18, 20–29 |
| Fallos y excepciones | Propiedades 6–7 más ejemplos de Bloc |
| UI y accesibilidad | Pruebas de widget y semántica |
| Hardware real y nativo | Integración y verificación manual |
| Configuración y compilación | Pruebas de humo y CI |
