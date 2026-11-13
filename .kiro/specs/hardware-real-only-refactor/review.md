# Revisión: refactor "hardware-real-only"

## Objetivo

Quitar toda simulación de hardware de `lib/` y usar siempre las implementaciones `Real*`,
de forma que la app funcione exclusivamente con el hardware real del teléfono Android.
Un fallo real de hardware debe mostrarse como error tipado con botón de reintento, nunca
como un cambio silencioso a una implementación simulada.

## Dato clave del análisis

En `support_matrix.dart`, los 21 componentes ya están marcados `available` en
**Android** (la plataforma objetivo). Es decir: en Android, el modo simulado hoy solo se
activa por (a) el interruptor global "Forzar modo simulado", o (b) un fallo real de sonda
o de plugin en tiempo de ejecución. Quitar la simulación **no reduce funcionalidad en
Android**: solo cambia qué pasa cuando algo falla (se informa el error, no se sustituye
por datos falsos).

## Alcance del análisis (`lib/`)

- **~80 archivos** mencionan `Mock`, `isMock`, `forceMock` o "simulado".
- **17 clases `Mock*`** en `lib/data/**` (una por servicio: audio, biometría, cámara,
  BLE, red, NFC, GPS, háptica, FFI, permisos, 6 sensores, batería).
- **1 archivo de regla** (`domain/rules/mock_selection.dart`) a eliminar.
- **22 de ~39 archivos de test** referencian directamente lo que se va a eliminar.
- El `AndroidManifest.xml` **ya tiene** todos los permisos pedidos (cámara, micrófono,
  ubicación fina/gruesa, NFC, Bluetooth scan/connect, vibración, `USE_BIOMETRIC`,
  Internet); no se esperan cambios ahí.

Detalle completo por archivo y por capa en `evidence/refactoring-analysis.md`.

## Plan de ejecución (15 pasos atómicos, cada uno deja la app compilable)

| # | Acción | Riesgo |
|---|---|---|
| 1 | Dominio: quitar `Availability.simulated`; `support_matrix` pasa todo `simulated`→`unsupported`; `availability_resolver` sin `hasMock`; `canOpenDemo` solo `available`; borrar `mock_selection.dart` | medio |
| 2 | DI: `HardwareRegistry` siempre registra `Real*`; NFC solo Android/iOS, luz/proximidad solo Android devuelven `UnsupportedFailure` fuera de esas plataformas; almacenamiento siempre `RealStorageService`; quitar `forceMock`/`setForceMock`/`usesMock`/`isMockFor` | medio |
| 3 | Sensores reales (giroscopio, magnetómetro, barómetro, proximidad, luz, acelerómetro): quitar fallback a `Mock*`, `MissingPluginException` → `UnsupportedFailure` en español | bajo |
| 4 | Fibonacci: si la biblioteca FFI no carga, se muestra el resultado de Dart como "solo Dart medido" (sin etiqueta "simulado") | bajo |
| 5 | GPS: quitar `PositionSource.mock`; sin consentimiento o con fallo de red se muestra el error con reintento, no coordenadas fijas | medio |
| 6 | `DemoScaffold`: quitar el chip "Simulado" (parámetro `isMock`) y actualizar ~16 vistas que lo usan | bajo |
| 7 | `SensorStreamBloc`/`State`/`Event` genérico: quitar fallback/`isMock`/deslizante manual; afecta barómetro, luz, proximidad, giroscopio, magnetómetro | medio |
| 8 | `AccelerometerBloc`: quitar `isMock`/`fallbackService`/`onDrag` (arrastre táctil que solo servía al mock) | bajo |
| 9 | Biometría: quitar `BiometricSimulatedResult` y los botones "Simular éxito/fallo" | bajo |
| 10 | Batería: quitar el servicio mock de respaldo; un fallo se muestra con reintento | bajo |
| 11 | Platform Views: quitar `SimulatedNativeView` y `forceSimulated` | bajo |
| 12 | Home: quitar el interruptor "Forzar modo simulado" (bloc, página, strings, router) | bajo |
| 13 | `demo_pages.dart`: quitar todo uso de `Mock*` e `isMock` al construir cada demo | medio |
| 14 | Mover las 17 clases `Mock*` de `lib/data/**` a `test/support/mocks/**` (o eliminarlas si ninguna prueba las necesita) | bajo |
| 15 | Actualizar las ~22 pruebas afectadas y revisar el resto de la suite | medio |

Después de los 15 pasos: generación/actualización de pruebas para cubrir el nuevo
comportamiento (umbrales 95 % dominio / 85 % datos y BLoC / 70 % páginas), auditoría de
`@code-auditor`, y los dos documentos obligatorios (`evidence/refactoring-report.md` y
`docs/refactoring/hardware-real-only-refactoring-{fecha}.md`).

## Decisiones de diseño que tomo salvo objeción

1. **GPS sin red/consentimiento**: en vez de coordenadas fijas "Simulado", se muestra el
   fallo tipado (`PermissionFailure` sin consentimiento, o el fallo de red) con botón de
   reintento, igual que cualquier otro fallo de hardware.
2. **Fibonacci**: cuando la biblioteca nativa no carga, se sigue mostrando el resultado
   calculado en Dart (es información real, no simulada), pero sin la etiqueta "Simulado";
   el texto indica que solo se midió la parte Dart.
3. **Acelerómetro - arrastre táctil (`onDrag`)**: se elimina porque en el código actual
   solo alimenta `MockAccelerometerService.drag`; no tiene contraparte en el sensor real.
4. **Platform Views fuera de Android/iOS**: como la demo ya no se puede abrir si el
   componente es `unsupported` (regla `canOpenDemo`), `SimulatedNativeView` queda sin
   punto de entrada alcanzable; se elimina en vez de dejarla como código muerto.
5. **Mock\* de `lib/data/\*\*`**: se intentarán mover a `test/support/mocks/` para que las
   pruebas unitarias de BLoCs sigan pudiendo inyectar un `AccelerometerService` o
   `BatteryService` falso sin tocar producción. Si alguna no tiene uso ni en pruebas, se
   elimina directamente.
6. **Almacenamiento**: `HardwareRegistry` registra siempre `RealStorageService`
   (`documents()`/`temporary()`); en Web no se garantiza que funcione, pero no es el
   objetivo (el dispositivo real es Android).

## Pregunta para continuar

He analizado `lib/` por completo y preparado un plan de refactorización de 15 pasos
atómicos (arriba). ¿Confirmas que proceda con la ejecución completa (código + pruebas +
auditoría + documentación)?
