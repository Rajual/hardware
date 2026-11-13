# Análisis de refactorización: hardware-real-only

## Arquitectura actual

- Clean Architecture: `lib/domain` (entidades, fallos, reglas, contratos de servicio) →
  `lib/data` (implementaciones Real*/Mock*) → `lib/presentation` (Bloc/Cubit + vistas) →
  `lib/app` (router, ensamblado de páginas de demo).
- DI manual con GetIt a través de `HardwareRegistry` (`lib/core/di/hardware_registry.dart`)
  y `service_locator.dart`. No se usa `injectable`.
- Errores: `Either<HardwareFailure, T>` (`fpdart`) en toda la capa de dominio; jerarquía
  sellada en `lib/domain/failures/hardware_failure.dart`.
- 21 componentes de hardware (`ComponentId`), matriz de soporte 21×6 plataformas
  (`lib/core/platform/support_matrix.dart`).

## Mecanismo de simulación a eliminar

1. `Availability` tiene 3 valores: `available`, `simulated`, `unsupported`.
2. `availability_resolver.resolve()` decide `simulated` cuando la sonda falla o la matriz
   dice "no soportado", **si hay mock** (`hasMock`); si no hay mock, `unsupported`.
3. `HardwareRegistry.usesMock`/`isMockFor` deciden si se registra `Real*` o `Mock*` por
   componente, combinando disponibilidad + el interruptor global `forceMock`
   (`domain/rules/mock_selection.shouldUseMock`).
4. Varios `Real*Service` (giroscopio, magnetómetro, barómetro, proximidad, luz,
   acelerómetro) caen a su `Mock*` interno ante `MissingPluginException`.
5. GPS: `PositionSource.mock` con coordenadas fijas (4.7110, -74.0721) cuando no hay
   consentimiento para la resolución por IP o esta falla (`domain/rules/ip_fallback.dart`).
6. Fibonacci: si la biblioteca FFI no carga, calcula en Dart y marca `isMock: true`.
7. `DemoScaffold` muestra un chip "Simulado" (parámetro `isMock`) en casi todas las demos.
8. `HomeBloc`/`HomePage` tienen un interruptor "Forzar modo simulado" que re-registra todo
   el DI en caliente (`HomeForceMockChanged`, `HardwareRegistry.setForceMock`).
9. `SensorStreamBloc` (base genérica de barómetro/luz/proximidad) tiene
   `fallbackWatch`/`isMockProbe`/`isMock`/`initialMockValue`/`onMockValue`/
   `SensorMockValueChanged`, y las vistas de luz/proximidad muestran un `MockSlider` para
   fijar manualmente el valor simulado.
10. `AccelerometerBloc.onDrag`/`AccelDragged` solo alimentan `MockAccelerometerService.drag`
    (arrastre táctil que mueve el acelerómetro simulado); sin mock, no tiene función real.
11. `BiometricEvent.BiometricSimulatedResult` + botones "Simular éxito/fallo".
12. `BatteryBloc` cae a un `BatteryService` mock de respaldo si el real falla.
13. `NativeView.forceSimulated` + `SimulatedNativeView` (Platform Views).

## Matriz de soporte en Android (plataforma objetivo real)

En `support_matrix.dart`, **todos** los 21 componentes ya están marcados como `available`
en `AppPlatform.android`. Ningún componente usa hoy `simulated` en Android: el modo
simulado solo se activa en Android por (a) fallo de sonda/plugin en tiempo de ejecución, o
(b) el interruptor global "Forzar modo simulado". Esto confirma que, en el dispositivo
Android real objetivo, quitar la simulación no reduce funcionalidad: solo cambia el
comportamiento ante un fallo real de hardware (de "cambiar a mock" a "mostrar error con
reintento").

En el resto de plataformas (iOS, Web, macOS, Windows, Linux) varias filas usan
`simulated`; pasan a `unsupported` según el alcance pedido.

## Inventario de archivos afectados en `lib/`

### Mock* en `lib/data/**` (candidatos a mover a `test/support/mocks/` o eliminar)

```
lib/data/audio/mock_audio_services.dart
lib/data/biometrics/mock_biometric_service.dart
lib/data/camera/mock_camera_service.dart
lib/data/connectivity/mock_ble_service.dart
lib/data/connectivity/mock_network_service.dart
lib/data/connectivity/mock_nfc_service.dart
lib/data/gps/mock_gps_service.dart
lib/data/haptics/mock_haptics_service.dart
lib/data/native/mock_fibonacci_service.dart
lib/data/permissions/mock_permission_gateway.dart
lib/data/sensors/mock_accelerometer_service.dart
lib/data/sensors/mock_barometer_service.dart
lib/data/sensors/mock_gyroscope_service.dart
lib/data/sensors/mock_light_sensor_service.dart
lib/data/sensors/mock_magnetometer_service.dart
lib/data/sensors/mock_proximity_service.dart
lib/data/system/mock_battery_service.dart
```
Más `lib/data/gps/http_ip_location_service.dart` (contiene `MockIpLocationService`, se
separa) y `lib/domain/rules/mock_selection.dart` (se elimina).

### Dominio / core (lógica de disponibilidad y DI)

```
lib/domain/entities/availability.dart
lib/core/platform/availability_resolver.dart
lib/core/platform/support_matrix.dart
lib/domain/rules/card_rules.dart
lib/domain/rules/mock_selection.dart              (eliminar)
lib/core/di/hardware_registry.dart
lib/core/di/service_locator.dart
```

### Sensores reales con fallback a mock

```
lib/data/sensors/real_gyroscope_service.dart
lib/data/sensors/real_magnetometer_service.dart
lib/data/sensors/real_barometer_service.dart
lib/data/sensors/real_proximity_service.dart
lib/data/sensors/real_light_sensor_service.dart
lib/data/sensors/real_accelerometer_service.dart
lib/data/sensors/sensor_stream_adapter.dart        (adapta onMissingPlugin -> UnsupportedFailure)
```

### GPS / Fibonacci

```
lib/domain/entities/geo_position.dart
lib/domain/rules/ip_fallback.dart
lib/data/gps/mock_gps_service.dart (eliminar)
lib/data/gps/http_ip_location_service.dart (quitar MockIpLocationService)
lib/presentation/demos/gps/bloc/gps_bloc.dart
lib/presentation/demos/gps/bloc/gps_state.dart
lib/presentation/demos/gps/view/gps_view.dart
lib/domain/entities/fibonacci_result.dart
lib/data/native/real_fibonacci_service.dart
lib/data/native/mock_fibonacci_service.dart (eliminar/mover)
lib/presentation/demos/ffi/bloc/ffi_cubit.dart
lib/presentation/demos/ffi/view/ffi_view.dart
```

### DemoScaffold y vistas que pasan `isMock`

```
lib/presentation/widgets/demo_scaffold.dart
lib/presentation/demos/accelerometer/view/accelerometer_view.dart
lib/presentation/demos/audio/view/audio_view.dart
lib/presentation/demos/barometer/view/barometer_view.dart
lib/presentation/demos/battery/view/battery_view.dart
lib/presentation/demos/biometrics/view/biometric_view.dart
lib/presentation/demos/ble/view/ble_view.dart
lib/presentation/demos/camera/view/camera_view.dart
lib/presentation/demos/ffi/view/ffi_view.dart
lib/presentation/demos/gps/view/gps_view.dart
lib/presentation/demos/gyroscope/view/gyroscope_view.dart
lib/presentation/demos/haptics/view/haptics_view.dart
lib/presentation/demos/light/view/light_view.dart
lib/presentation/demos/magnetometer/view/magnetometer_view.dart
lib/presentation/demos/network/view/network_view.dart
lib/presentation/demos/nfc/view/nfc_view.dart
lib/presentation/demos/platform_views/view/platform_views_view.dart
lib/presentation/demos/proximity/view/proximity_view.dart
lib/presentation/demos/storage/view/storage_view.dart
```

### Sensor stream genérico (base de barómetro, luz, proximidad)

```
lib/presentation/demos/sensor_stream/bloc/sensor_stream_bloc.dart
lib/presentation/demos/sensor_stream/bloc/sensor_stream_state.dart
lib/presentation/demos/sensor_stream/bloc/sensor_stream_event.dart
lib/presentation/demos/sensor_stream/widgets/sensor_demo_widgets.dart (quitar MockSlider)
lib/presentation/demos/barometer/bloc/barometer_bloc.dart
lib/presentation/demos/light/bloc/light_bloc.dart
lib/presentation/demos/light/view/light_view.dart
lib/presentation/demos/proximity/bloc/proximity_bloc.dart
lib/presentation/demos/proximity/view/proximity_view.dart
lib/presentation/demos/gyroscope/bloc/gyroscope_bloc.dart
lib/presentation/demos/magnetometer/bloc/magnetometer_bloc.dart
```

### Otras demos con lógica de simulación propia

```
lib/presentation/demos/accelerometer/bloc/accelerometer_bloc.dart   (onDrag/fallbackService)
lib/presentation/demos/accelerometer/bloc/accelerometer_event.dart  (AccelDragged)
lib/presentation/demos/accelerometer/bloc/accelerometer_state.dart  (isMock)
lib/presentation/demos/biometrics/bloc/biometric_bloc.dart          (BiometricSimulatedResult)
lib/presentation/demos/biometrics/bloc/biometric_event.dart
lib/presentation/demos/battery/bloc/battery_bloc.dart                (mock de respaldo)
lib/presentation/demos/battery/view/battery_view.dart
lib/presentation/demos/platform_views/native_view.dart               (forceSimulated/SimulatedNativeView)
lib/presentation/demos/platform_views/bloc/platform_views_cubit.dart (sin cambios funcionales)
lib/presentation/demos/platform_channels/bloc/platform_channels_cubit.dart (isMock informativo)
```

### Home / router

```
lib/presentation/home/bloc/home_bloc.dart     (forceMock, HomeForceMockChanged, mocks set)
lib/presentation/home/home_page.dart          (interruptor)
lib/presentation/home/home_strings.dart       (textos)
lib/app/app_router.dart                        (wiring de forceMock)
lib/app/demo_pages.dart                        (uso extensivo de Mock* e isMock)
```

### Almacenamiento

```
lib/core/di/hardware_registry.dart  (MemoryStorageService en Web -> siempre RealStorageService)
lib/data/system/memory_storage_service.dart (queda sin uso en producción; se evalúa si test lo necesita)
```

## AndroidManifest.xml

Ya declara: `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_WIFI_STATE`, `CAMERA`,
`RECORD_AUDIO`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `BLUETOOTH_SCAN`,
`BLUETOOTH_CONNECT`, `BLUETOOTH`/`BLUETOOTH_ADMIN` (legado ≤30), `NFC`, `VIBRATE`,
`USE_BIOMETRIC`. **No se requieren cambios** salvo que el análisis de ejecución detecte lo
contrario.

## Pruebas afectadas (22 de ~39 archivos referencian Mock/isMock/forceMock/simulado)

```
test/architecture/startup_isolation_test.dart
test/core/di/hardware_registry_test.dart
test/core/platform/availability_properties_test.dart
test/data/native/device_info_channel_test.dart
test/data/permissions/permission_gateway_test.dart
test/domain/rules/decision_rules_properties_test.dart
test/presentation/connectivity_blocs_test.dart
test/presentation/demo_scaffold_test.dart
test/presentation/demos/accelerometer/accelerometer_bloc_test.dart
test/presentation/demos/audio/audio_bloc_examples_test.dart
test/presentation/demos/audio/audio_bloc_test.dart
test/presentation/demos/battery/battery_bloc_examples_test.dart
test/presentation/demos/biometrics/biometric_bloc_test.dart
test/presentation/demos/camera/camera_bloc_examples_test.dart
test/presentation/demos/connectivity/connectivity_bloc_examples_test.dart
test/presentation/demos/gps/gps_bloc_test.dart
test/presentation/demos/haptics/haptics_view_test.dart
test/presentation/demos/storage/storage_bloc_examples_test.dart
test/presentation/home_page_test.dart
test/presentation/permission_flow_bloc_test.dart
test/presentation/sensor_stream_bloc_test.dart
test/support/isolation.dart
test/widget_test.dart
```

Los otros ~17 archivos (p. ej. `test/core/lifecycle/*`, `test/core/logging/*`,
`test/core/theme/*`, `test/domain/entities/*`) no mencionan simulación y se dejan como
están salvo que una dependencia transitiva cambie de forma (se revisa en ejecución).
