# Design Document

## Overview

Este diseño añade una capa de aprendizaje interactivo sobre las demos de hardware reales existentes. No sustituye los BLoCs de sensor actuales: los reutiliza como fuente de muestras y les suma tres piezas independientes:

- Un **motor de retos** de dominio (puro y determinista) que decide cuándo un paso se cumple.
- Un **conjunto de visualizaciones** dibujadas con `CustomPaint`, alimentadas por una ventana de 10 s.
- Una **capa de explicación** (panel, bloque de código, explicador de fallos) con textos centralizados en español.

### Decisiones de diseño y justificación

- **Lógica en el dominio, textos en presentación.** Las funciones puras devuelven enumeraciones y números (por ejemplo `AccelPose.flat`). El `LearningTexts` de presentación convierte cada clave en español. Así el dominio sigue libre de Flutter y de idioma, y las pruebas de propiedades no dependen de cadenas.
- **Reutilizar `SensorStreamBloc` y `UiRateLimiter`.** El detector consume las muestras que el BLoC ya publicó tras el limitador (Supuesto S1). No hay segundas suscripciones al hardware, lo que respeta el ciclo de vida y evita competir por el sensor.
- **El tiempo sale de las muestras, no del reloj.** El motor calcula el tiempo máximo de un paso con las marcas de tiempo de las observaciones. La pausa se detecta como un hueco entre observaciones y se descuenta. Así el motor es determinista y la pausa por ciclo de vida no agota pasos.
- **Detectores inmutables.** Cada `StepDetector` es un objeto de valor que devuelve su siguiente estado. No hay temporizadores ni `Stream` dentro del dominio.
- **Cubits para estado local de la experiencia.** `ChallengeCubit`, `SeriesCubit` y `TrailCubit` son cubits ligeros. Los BLoCs de sensor conservan sus eventos y su transformador `restartable`.
- **Sin dependencias nuevas.** Todo se dibuja con `CustomPaint`, `RepaintBoundary` y `Semantics` (Supuesto S12).
- **Fragmentos de código verificados.** Cada fragmento del bloque "Cómo lo hace el código" declara su archivo de origen. Una prueba comprueba que el texto sigue en ese archivo, para evitar que la documentación se desfase del código.
- **Rastro de GPS relativo y opt-in.** Se proyectan puntos a metros respecto del primer punto válido. Las coordenadas absolutas no llegan al estado de presentación del rastro.

### Investigación y fuentes

- Fórmula de altitud barométrica internacional: `h = 44330 · (1 − (p / p0)^(1/5.255))`, con `p` y `p0` en hPa. Es la fórmula estándar de la atmósfera internacional ISA; se usa solo para altura relativa.
- Haversine: distancia sobre una esfera con radio medio terrestre de 6 371 008.8 m. Adecuada para distancias cortas con error menor al 0.5 %.
- Filtro complementario: `ángulo = alfa · (ángulo + w · dt) + (1 − alfa) · ángulo_acel`, con `alfa` típico de 0.98. Es la técnica habitual para sensores de bajo costo.
- Magnitud del campo magnético terrestre: entre 25 µT y 65 µT en la superficie; valores fuera de ese rango sugieren interferencia local (imanes, metal, altavoces).
- Rangos de iluminancia de referencia: menos de 10 lx es casi oscuridad; 100–500 lx es iluminación interior; más de 1000 lx es exterior diurno.

Estas referencias son de conocimiento técnico general y se incorporan a las constantes del dominio (Supuesto S2).

## Architecture

```mermaid
flowchart TB
    subgraph Presentation["lib/presentation"]
        View["Demo view (migrada a InteractiveDemoTemplate)"]
        Sensor["SensorStreamBloc / AccelerometerBloc / GpsBloc"]
        Ch["ChallengeCubit&lt;O&gt;"]
        Ser["SeriesCubit"]
        Trail["TrailCubit"]
        Widgets["ExplanationPanel, ChallengeCard, CodeInsightCard, FailureExplainer"]
        Painters["Painters CustomPaint"]
        Texts["LearningTexts, CodeInsights, Curiosities"]
    end
    subgraph Domain["lib/domain"]
        Engine["ChallengeEngine&lt;O&gt; + StepDetector"]
        Rules["Reglas puras: tilt, shake, distance, light, audio, altitude, angle, heading, filters, fusion"]
        Window["SampleWindow"]
        Explain["interpret* y explainFailure"]
    end
    subgraph Core["lib/core"]
        Rate["UiRateLimiter"]
        Life["LifecycleCoordinator"]
        Log["SecureLogger"]
    end
    Sensor -->|muestras tras limitador| View
    View -->|observe| Ch
    View -->|add| Ser
    View -->|addPoint| Trail
    Ch --> Engine
    Engine --> Rules
    Ser --> Window
    Ser --> Rate
    Trail --> Rules
    Widgets --> Texts
    Widgets --> Explain
    Painters --> Ser
    Life --> Sensor
    Life --> Ch
    Log --> Widgets
```

### Flujo de una muestra

```mermaid
sequenceDiagram
    participant HW as Sensor real
    participant B as SensorStreamBloc
    participant V as Demo view (BlocListener)
    participant C as ChallengeCubit
    participant S as SeriesCubit
    participant P as Painter
    HW->>B: Result<Sample>
    B->>B: UiRateLimiter (30/s)
    B-->>V: state.lastSample
    V->>C: observe(observation, at)
    C->>C: engine.advance
    V->>S: add(values, at)
    S->>S: SampleWindow.append (10 s, 600)
    S->>S: Limitador_Repintado (15/s)
    S-->>P: snapshot de ventana
    P->>P: shouldRepaint si cambió la versión
```

### Estructura de archivos

```
lib/domain/entities/learning/
  challenge.dart            // ChallengeDefinition, StepSpec, StepStatus, ChallengeStatus, ChallengeProgress
  sample_window.dart        // TimedValue<T>, SampleWindow
  interpretation.dart       // enumeraciones de claves de interpretación y categorías
  failure_explanation.dart  // FailureCause, SuggestedAction, FailureExplanation
lib/domain/rules/learning/
  challenge_engine.dart     // ChallengeEngine<O>, StepDetector<O>, StepAdvance
  tilt_rules.dart           // tiltAngleDegrees, classifyAccelPose, FlatDetector, TiltDetector
  peak_rules.dart           // PeakCounter (sacudida y pasos)
  distance_rules.dart       // haversineMeters, DistanceAccumulator, WalkDetector
  light_rules.dart          // classifyLux, CoverDetector, UncoverDetector
  audio_rules.dart          // classifyDecibels, QuietThenSpeakDetector
  altitude_rules.dart       // relativeAltitudeMeters, FloorClimbDetector
  angle_rules.dart          // normalizeDegrees, AngleIntegrator, TurnDetector
  heading_rules.dart        // headingDegrees, cardinalOf, hasMagneticInterference, NorthDetector
  proximity_rules.dart      // NearFarDetector
  filters.dart              // LowPassFilter, ComplementaryFilter
  trail_rules.dart          // RelativeTrail, projectToMeters
  chart_mapping.dart        // valueToFraction, fractionToY
  suggestion_rules.dart     // DarkModeSuggester
  failure_rules.dart        // explainFailure
  interpretation_rules.dart // interpretAccel, interpretLux, ... (devuelven claves + números)
  challenge_catalog.dart    // definiciones de retos por hardware (datos)
lib/presentation/learning/
  content/learning_texts.dart   // Catalogo_Textos: claves → español
  content/code_insights.dart    // fragmentos reales + archivo de origen + tema teórico
  content/curiosities.dart      // Tarjeta_Curiosidades por hardware
  bloc/challenge_cubit.dart, series_cubit.dart, trail_cubit.dart
  widgets/interactive_demo_template.dart, explanation_panel.dart,
          code_insight_card.dart, challenge_card.dart, failure_explainer.dart,
          curiosities_card.dart, legend.dart
  painters/live_chart_painter.dart, bubble_level_painter.dart,
           compass_painter.dart, rotation_painter.dart,
           level_meter_painter.dart, trail_painter.dart
  theme/viz_palette.dart        // colores y patrones accesibles
```

Las reglas de importación existentes siguen vigentes: `lib/domain/**` no importa Flutter, plugins, `data` ni `presentation`; `lib/presentation/**` no importa `data` ni plugins.

### Fases

| Fase | Contenido |
|------|-----------|
| 1 | `challenge.dart`, `challenge_engine.dart`, `sample_window.dart`, `SeriesCubit`, `ChallengeCubit`, `LiveChartPainter`, `InteractiveDemoTemplate`, `ExplanationPanel`, `CodeInsightCard`, `FailureExplainer`, `LearningTexts`; demos piloto: acelerómetro, GPS, luz |
| 2 | Giroscopio, magnetómetro, barómetro, proximidad, háptica, audio, batería, cámara, biometría; temas teóricos nuevos |
| 3 (opcional) | Mini-aplicaciones, `ComplementaryFilter`, Laboratorio_Multisensor, selector de frecuencia extendido, Tarjeta_Curiosidades |

## Components and Interfaces

### Dominio: motor de retos

```dart
/// Resultado de avanzar un detector con una observación.
class StepAdvance<O> {
  const StepAdvance({required this.next, required this.progress, required this.done});
  final StepDetector<O> next; // nuevo estado del detector
  final double progress;      // en [0, 1]
  final bool done;
}

/// Detector inmutable de un paso. Sin reloj, sin efectos laterales.
abstract interface class StepDetector<O> {
  StepAdvance<O> advance(O observation, DateTime at);
  StepDetector<O> reset();
}

class StepSpec<O> {
  const StepSpec({required this.id, required this.timeoutSeconds, required this.detector});
  final StepKey id;              // enumeración, el texto vive en LearningTexts
  final int timeoutSeconds;
  final StepDetector<O> detector;
}

enum StepStatus { pending, inProgress, completed, timedOut, skipped }

class ChallengeProgress extends Equatable {
  final List<StepStatus> steps;
  final int currentIndex;             // -1 cuando no hay paso en curso
  final double currentProgress;       // [0, 1]
  final DateTime? currentStartedAt;
  final Duration pausedTotal;         // huecos descontados
  final DateTime? lastObservationAt;
  bool get isCompleted;               // todos completed u omitidos y al menos uno completed
}

class ChallengeEngine<O> {
  ChallengeEngine(List<StepSpec<O>> steps);
  ChallengeProgress start();
  ChallengeProgress advance(ChallengeProgress p, O observation, DateTime at);
  ChallengeProgress skip(ChallengeProgress p);
  ChallengeProgress retryStep(ChallengeProgress p);
  ChallengeProgress reset();          // igual a start()
}
```

Reglas del motor:

- `advance` ignora la observación si `isFinite` no se cumple para algún componente numérico (Req. 1.11). Los tipos de observación exponen `bool get isValid`.
- Tiempo transcurrido del paso = `at − currentStartedAt − pausedTotal`. Si entre `lastObservationAt` y `at` hay más de 2 s, el hueco se suma a `pausedTotal` (pausa de ciclo de vida o sensor detenido). Con ello la pausa no agota pasos (Req. 14.3).
- Si el tiempo transcurrido supera `timeoutSeconds`, el paso pasa a `timedOut` y el reto se detiene a la espera de `retryStep`, `skip` o `reset`.
- Al completarse un paso, el siguiente detector arranca con estado reiniciado y `currentStartedAt = at`.
- `skip` marca `skipped`, avanza al siguiente paso y no cuenta como completado (Req. 1.7).

### Dominio: observaciones y detectores por hardware

| Hardware | Observación | Detectores | Funciones puras |
|----------|-------------|------------|-----------------|
| Acelerómetro | `AccelObservation(x, y, z)` | `FlatDetector`, `TiltDetector`, `PeakCounter` | `tiltAngleDegrees`, `classifyAccelPose` |
| GPS | `FixObservation(distanceStepMeters, accuracyMeters)` derivada | `WalkDetector` | `haversineMeters`, `DistanceAccumulator` |
| Luz | `double lux` | `CoverDetector`, `UncoverDetector` | `classifyLux` |
| Giroscopio | `GyroObservation(wz, at)` | `TurnDetector` | `AngleIntegrator`, `normalizeDegrees` |
| Magnetómetro | `MagObservation(x, y, z)` | `NorthDetector` | `headingDegrees`, `cardinalOf`, `hasMagneticInterference` |
| Barómetro | `double hPa` | `FloorClimbDetector` | `relativeAltitudeMeters`, `LowPassFilter` |
| Proximidad | `bool near` | `NearFarDetector` | — |
| Audio | `double dB` | `QuietThenSpeakDetector` | `classifyDecibels` |
| Háptica, batería, cámara, biometría | evento del servicio | pasos controlados por el cubit del servicio | — |

Para GPS, el `ChallengeCubit<FixObservation>` no recibe coordenadas: la vista llama a `DistanceAccumulator.add(position)`, que mantiene la última posición válida en memoria y entrega solo el incremento en metros y la precisión. Así el detector y el estado del cubit nunca contienen latitud ni longitud (Req. 3.8, 17.1).

### Dominio: ventana de muestras

```dart
class TimedValue<T> { const TimedValue(this.value, this.at); final T value; final DateTime at; }

class SampleWindow<T> extends Equatable {
  const SampleWindow._(this._items, this.version);
  static const Duration span = Duration(seconds: 10);
  static const int maxSamples = 600;
  SampleWindow<T> append(T value, DateTime at); // descarta anteriores a 10 s y fuera de orden
  List<TimedValue<T>> get items;                // solo lectura
  final int version;                            // incrementa cuando cambia el contenido
}
```

`append` descarta una muestra con `at` anterior a la última retenida (Req. 8.5), elimina las más antiguas que `at − 10 s` y recorta por la cabeza hasta 600 elementos (Supuesto S14).

### Dominio: mapeos de visualización

```dart
double valueToFraction(double value, double min, double max); // [0,1], recorta
double bubbleRadiusFraction(double x, double y, double range); // magnitud ≤ 1, dirección conservada
```

`indicatorOffset` y `compassDegrees` de `sensor_display.dart` se conservan. El nivel burbuja usa `indicatorOffset` con recorte circular adicional.

### Dominio: explicación de fallos

```dart
enum FailureCause {
  permissionDenied, unsupported, timeout, cancelled,
  lockedOutTemporary, lockedOutPermanent, notEnrolled,
  deviceBusy, io, unknown,
}
enum SuggestedAction { retry, openSettings, waitAndRetry, enrollBiometrics, none }

class FailureExplanation extends Equatable {
  final FailureCause cause;
  final List<SuggestedAction> actions;
  final ComponentId? component; // para personalizar el texto
}

FailureExplanation explainFailure(HardwareFailure failure, {ComponentId? component});
```

La explicación no incluye el mensaje del fallo. El mensaje técnico original se puede mostrar en un bloque plegable "Detalle técnico", siempre pasado por `SecureLogger.mask` (Req. 7.8).

### Presentación: cubits

```dart
class ChallengeCubit<O> extends Cubit<ChallengeProgress> {
  ChallengeCubit(ChallengeEngine<O> engine);
  void observe(O observation, DateTime at);
  void skip(); void retryStep(); void reset();
}

class SeriesCubit extends Cubit<SeriesState> {
  SeriesCubit({required int seriesCount, UiRateLimiter<int>? repaintLimiter}); // 15/s por defecto
  void add(List<double> values, DateTime at); // siempre ingiere; emite según el limitador
  void clear();
}

class TrailCubit extends Cubit<TrailState> {
  TrailCubit();                 // desactivado por defecto
  void enable(); void disable(); void clear();
  void addFix({required double latitude, required double longitude, required double accuracy});
}
```

- `SeriesCubit` guarda la ventana completa pero emite un estado nuevo solo cuando el `Limitador_Repintado` lo acepta, de modo que los painters redibujan como máximo 15 veces por segundo (Req. 8.6, 14.6).
- `TrailCubit` convierte latitud y longitud a metros relativos al primer punto válido con `projectToMeters`. No guarda las coordenadas del origen en el estado emitido; solo las usa de forma interna en memoria como `_origin` privado, que se descarta en `clear()` y en `close()`.
- Los cubits no abren suscripciones propias. Reciben datos desde la vista y se pausan con el BLoC de sensor: cuando el BLoC emite `subscriptionActive = false`, no llegan muestras y el motor no avanza.
- `ChallengeCubit` y `SeriesCubit` se cierran en el `onDispose` del `DemoScaffold`.

### Presentación: widgets

| Widget | Responsabilidad |
|--------|-----------------|
| `InteractiveDemoTemplate` | Organiza secciones en el orden del Req. 13.1 dentro de `DemoScaffold`; cada sección es opcional |
| `ExplanationPanel` | Muestra "¿Qué estoy viendo?": frase, unidad, rango normal, aviso de valor inusual |
| `ChallengeCard` | Lista de pasos con estado, barra de progreso, botones Iniciar, Omitir, Reintentar, Reiniciar |
| `CodeInsightCard` | Fragmento monoespaciado seleccionable, archivo de origen, botón "Ver teoría" |
| `FailureExplainer` | Sustituye al banner de error con causa, acciones y detalle técnico plegable; conserva el reintento |
| `CuriositiesCard` | Precisión típica, límites y curiosidad (fase 3) |
| `LiveChart` | `RepaintBoundary` + `CustomPaint(LiveChartPainter)` + leyenda + `Semantics` |
| `BubbleLevel`, `CompassDial`, `PhoneRotation`, `LevelMeter`, `TrailView` | Visualizaciones específicas, cada una con `RepaintBoundary` y `Semantics` |

Reglas comunes:

- Cada widget que muestra un valor de dibujo usa `Semantics(label: …, liveRegion: false)` con un resumen actualizado como máximo una vez por segundo. Se implementa con un `UiRateLimiter<String>(maxPerSecond: 1)` sobre la etiqueta.
- Los anuncios de cambio de paso o de categoría usan `Semantics(liveRegion: true)`.
- Los painters reciben `Brightness`/alto contraste mediante `VizPalette`, que usa colores con contraste verificado por `contrastRatio` y un patrón de trazo (continuo, discontinuo, punteado) por serie.
- Si `MediaQuery.disableAnimations` es verdadero, los painters no usan interpolaciones; solo dibujan el último estado.
- `shouldRepaint` compara `SampleWindow.version`, no la lista, para evitar comparaciones costosas.

### Integración con el DemoScaffold y el ciclo de vida

La vista migrada mantiene el `DemoLifecycleBinding.forBloc` del BLoC de sensor. El binding pausa y reanuda el BLoC; los cubits de reto y serie no necesitan registro porque dependen de las muestras. El rastro de GPS y la ventana se liberan en `onDispose`. Para el motor, el hueco entre observaciones tras una pausa se descuenta del tiempo del paso (ver reglas del motor).

El enlace a la teoría reutiliza `onOpenTheory` del `DemoScaffold` y `theoryPath(id)` de `lib/app/demo_pages.dart`. En la fase 2 se añaden temas teóricos de sensores a `theoryTopics`, y `topicForDemo` los resuelve por `ComponentId`.

### Textos y fragmentos

`LearningTexts` es una clase abstracta final con métodos estáticos `String stepInstruction(StepKey)`, `String interpretation(InterpretationKey, {values})`, `String failureCause(FailureCause)`, `String action(SuggestedAction)`, `String rangeNote(ComponentId)`, `String unitName(ComponentId)`. Todos usan `switch` exhaustivo sobre enumeraciones, de modo que añadir una clave nueva sin texto produce un error de compilación.

`CodeInsight` contiene `id`, `sourcePath`, `snippet`, `summaryLabel` (etiqueta semántica) y `relatedDemo`. Una prueba arquitectónica lee `sourcePath`, normaliza espacios y verifica que contiene `snippet`.

### Definiciones de retos

`challenge_catalog.dart` contiene datos, no lógica. Ejemplo para el acelerómetro:

```dart
ChallengeEngine<AccelObservation>(const [
  StepSpec(id: StepKey.accelFlat, timeoutSeconds: 30, detector: FlatDetector()),
  StepSpec(id: StepKey.accelTilt, timeoutSeconds: 30, detector: TiltDetector()),
]);
```

## Data Models

### Constantes de dominio (Supuesto S2)

| Constante | Valor | Uso |
|-----------|-------|-----|
| `kFlatMinZ` | 9.3 m/s² | Acelerómetro plano |
| `kFlatMaxXY` | 0.8 m/s² | Acelerómetro plano |
| `kFlatHoldSeconds` | 1.0 s | Acelerómetro plano |
| `kTiltMinDegrees` | 30° | Inclinar |
| `kTiltHoldSeconds` | 0.5 s | Inclinar |
| `kMinReliableMagnitude` | 0.5 m/s² | Inclinación fiable |
| `kShakeThreshold` | 12 m/s² | Sacudida |
| `kShakeCount` / `kShakeWindowSeconds` | 3 / 1.5 s | Sacudida |
| `kStepMinIntervalMs` | 250 ms | Contador de pasos |
| `kWalkTargetMeters` | 20 m | Reto GPS |
| `kMaxFixAccuracyMeters` | 30 m | Descarte de fixes |
| `kGpsDistanceFilterMeters` | 5 m | Suscripción de seguimiento |
| `kDarkLuxThreshold` / `kBrightLuxThreshold` | 10 lx / 1000 lx | Categorías de luz |
| `kCoverDropRatio` | 0.8 | Tapar el sensor |
| `kTurnTargetDegrees` / `kTurnToleranceDegrees` | 90° / 10° | Reto giroscopio |
| `kMaxIntegrationDtSeconds` | 1.0 s | Integración angular |
| `kNorthToleranceDegrees` / `kNorthHoldSeconds` | 10° / 2 s | Reto magnetómetro |
| `kMinFieldMicroTesla` / `kMaxFieldMicroTesla` | 25 µT / 65 µT | Interferencia |
| `kFloorHeightMeters` / `kFloorClimbMeters` | 3.0 m / 2.5 m | Reto barómetro |
| `kAudioQuietDb` / `kAudioLoudDb` | umbrales definidos en el dominio | Categorías de audio |
| `kWindowSpanSeconds` / `kWindowMaxSamples` | 10 s / 600 | Ventana |
| `kChartRepaintPerSecond` | 15 | Limitador de repintado |
| `kTrailMaxPoints` | 200 | Rastro |
| `kDarkSuggestHoldSeconds` / `kSuggestCooldownSeconds` | 3 s / 60 s | Mini-aplicación de luz |

### Enumeraciones de claves

- `StepKey`: una por paso (por ejemplo `accelFlat`, `accelTilt`, `walk20m`, `lightCover`, `lightUncover`, `gyroTurn90`, `magNorth`, `baroClimbFloor`, `proxNear`, `proxFar`, `hapticCompare`, `audioQuiet`, `audioSpeak`, `batteryPlug`, `cameraShot`, `biometricAuth`).
- `InterpretationKey`: por ejemplo `accelFlat`, `accelTilted`, `accelFreeFall`, `accelUnusual`, `luxDark`, `luxIndoor`, `luxBright`, `gpsLowAccuracy`, `gpsGoodAccuracy`, `gyroStill`, `gyroRotating`, `magNormal`, `magInterference`, `baroNormal`, `baroUnusual`, `proxNear`, `proxFar`, `audioQuiet`, `audioConversation`, `audioLoud`, `waiting`.
- `LightCategory { dark, indoor, bright }`, `AudioCategory { quiet, conversation, loud }`, `Cardinal { n, ne, e, se, s, sw, w, nw }`.
- `Interpretation { InterpretationKey key; List<double> values; bool unusual; }`.

### Estado de presentación

```dart
class SeriesState extends Equatable {
  final SampleWindow<List<double>> window;
  final int seriesCount;
}

class TrailState extends Equatable {
  final bool enabled;
  final List<RelativePoint> points; // metros (dx, dy) relativos; máximo kTrailMaxPoints
}
class RelativePoint extends Equatable { final double dx; final double dy; }
```

### Modelo de serialización

No hay persistencia ni serialización: ningún modelo nuevo se guarda en disco ni se envía por red. Por eso no se define un formato de ida y vuelta.

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Reflexión de propiedades

Tras el análisis previo se consolidaron propiedades redundantes: las de transición del motor (1.2–1.4, 1.7) pasan a una única invariante de estados; determinismo y reinicio (1.8–1.10) se combinan; las propiedades de clasificadores de luz y audio comparten la forma "total y monótona"; el limitador de anuncios, de repintado en gráfica y de repintado en visualizaciones es un solo comportamiento del `UiRateLimiter`; rumbo, cardinal e interferencia se agrupan según el dato que miden. Los criterios de interfaz, de arquitectura y de configuración se cubren con pruebas de ejemplo, de widget y de humo, descritos en la estrategia de pruebas.

### Property 1: Invariante de estados del motor de retos

Para cualquier definición de reto con N ≥ 1 pasos y cualquier secuencia de observaciones, acciones `skip` y `retryStep`, el motor mantiene como máximo un paso en curso, los pasos anteriores al paso en curso no están pendientes ni en curso, y el reto se marca completado si y solo si el último paso se completó y ningún paso quedó en curso o pendiente; un paso omitido nunca cuenta como completado.

**Validates: Requirements 1.2, 1.3, 1.4, 1.7**

### Property 2: Progreso acotado

Para cualquier observación finita procesada en cualquier estado del motor, el progreso del paso en curso está dentro de [0.0, 1.0].

**Validates: Requirements 1.5**

### Property 3: Agotamiento por tiempo

Para cualquier paso con tiempo máximo T y cualquier secuencia de observaciones que no cumple la condición del detector y cuyas marcas descontadas las pausas superan T, el paso queda en estado agotado; mientras el tiempo descontado sea menor que T el paso no queda agotado.

**Validates: Requirements 1.6, 14.3**

### Property 4: Determinismo y reinicio

Para cualquier secuencia de observaciones con marcas no decrecientes, procesarla dos veces desde el estado inicial produce el mismo estado final, y reiniciar el motor desde cualquier estado alcanzado devuelve el estado inicial.

**Validates: Requirements 1.8, 1.9, 1.10**

### Property 5: Observaciones no finitas se ignoran

Para cualquier secuencia válida de observaciones, intercalar observaciones con valores NaN o infinitos en cualquier posición produce el mismo estado final que la secuencia sin ellas.

**Validates: Requirements 1.11**

### Property 6: Ángulo de inclinación acotado e invariante

Para cualquier vector (x, y, z) con magnitud de al menos 0.5 m/s², `tiltAngleDegrees` está en [0, 90], no cambia al multiplicar el vector por un factor positivo y no cambia al invertir el signo de z; para magnitudes menores a 0.5 m/s² devuelve 0° y marca la lectura como no fiable.

**Validates: Requirements 2.3, 2.4**

### Property 7: Detectores plano e inclinación con retención

Para cualquier secuencia de muestras del acelerómetro, `FlatDetector` completa solo si existe un tramo continuo de al menos 1 s con |z| ≥ 9.3 y |x|, |y| ≤ 0.8, y `TiltDetector` completa solo si existe un tramo continuo de al menos 0.5 s con ángulo ≥ 30°; una muestra fuera de la condición reinicia la retención.

**Validates: Requirements 2.1, 2.2**

### Property 8: Contador de picos coherente con un modelo de referencia

Para cualquier secuencia de magnitudes con marcas de tiempo, `PeakCounter` produce el mismo recuento que una implementación de referencia simple que cuenta cruces por umbral con intervalo mínimo, y los eventos contados están separados al menos por el intervalo mínimo configurado (250 ms para pasos); la sacudida se detecta si y solo si hay al menos 3 eventos en 1.5 s.

**Validates: Requirements 2.5, 19.1**

### Property 9: Haversine es una distancia válida

Para cualquier par de coordenadas válidas a y b, `haversineMeters(a, a)` es 0, `haversineMeters(a, b)` es mayor o igual que 0 y es igual a `haversineMeters(b, a)`, y para cualquier tercera coordenada c se cumple la desigualdad triangular con una tolerancia de 1e-6 m.

**Validates: Requirements 3.1, 3.2**

### Property 10: Acumulación de distancia con filtro de precisión

Para cualquier secuencia de posiciones con precisiones variables, la distancia acumulada es igual a la suma de las distancias entre posiciones válidas consecutivas (precisión ≤ 30 m), es no decreciente, y añadir posiciones con precisión mayor que 30 m en cualquier lugar no cambia el total; el paso se completa si y solo si el total alcanza 20 m.

**Validates: Requirements 3.3, 3.4, 3.5**

### Property 11: Clasificadores de escala totales y monótonos

Para cualquier iluminancia finita y no negativa, `classifyLux` devuelve la categoría que corresponde a los umbrales (menos de 10 oscuro, desde 10 hasta menos de 1000 interior, 1000 o más intensa), para cualquier par a ≤ b la categoría de a es de rango menor o igual que la de b, y para valores negativos o no finitos devuelve lectura inválida; `classifyDecibels` cumple la misma monotonía y totalidad sobre los niveles finitos.

**Validates: Requirements 4.1, 4.2, 4.3, 10.12**

### Property 12: Detectores de tapar y destapar

Para cualquier secuencia de lux con lectura base B, `CoverDetector` completa si y solo si aparece un valor en categoría oscuro que sea al menos un 80 % menor que B, y `UncoverDetector` completa si y solo si, después de eso, aparece un valor en categoría distinta de oscuro.

**Validates: Requirements 4.4, 4.5**

### Property 13: Interpretación total y catálogo completo

Para cualquier muestra finita de cualquier hardware, la función de interpretación devuelve una clave y valores finitos, y para cualquier clave de interpretación, de paso, de causa de fallo, de acción y de categoría, `LearningTexts` devuelve un texto no vacío y sin marcadores de plantilla sin resolver.

**Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3**

### Property 14: El limitador acota las emisiones por segundo

Para cualquier secuencia de marcas de tiempo no decrecientes y cualquier límite configurado (1 para anuncios y etiquetas semánticas, 15 para repintados), el número de emisiones aceptadas en cualquier ventana cerrada de 1 s es menor o igual que el límite y se conserva el orden de llegada.

**Validates: Requirements 5.4, 8.6, 9.9, 9.10, 14.6**

### Property 15: El explicador de fallos es total y distingue subtipos

Para cualquier `HardwareFailure` de cualquiera de los subtipos y cualquier mensaje, `explainFailure` devuelve una causa y al menos una acción, subtipos distintos producen causas distintas (con `LockedOutFailure` dividido por `permanent`), `PermissionFailure` incluye `retry` y `openSettings`, y `UnsupportedFailure` no incluye `retry`.

**Validates: Requirements 7.1, 7.2, 7.3, 7.4, 7.5**

### Property 16: El detalle técnico visible no contiene datos sensibles

Para cualquier mensaje de fallo al que se inserten coordenadas, direcciones IP, direcciones MAC o SSID, el texto del detalle técnico producido por el explicador (tras `SecureLogger.mask`) no contiene ninguno de esos valores.

**Validates: Requirements 7.8, 17.2**

### Property 17: Invariantes de la ventana de muestras

Para cualquier secuencia de muestras con marcas no decrecientes, `SampleWindow` retiene como máximo 600 muestras, la diferencia entre la última y la primera marca retenida es menor o igual que 10 s, las muestras retenidas conservan el orden de llegada, y la última muestra añadida siempre está retenida.

**Validates: Requirements 8.2, 8.3, 8.4, 14.7**

### Property 18: Las muestras fuera de orden se descartan

Para cualquier ventana y cualquier muestra con marca anterior a la última retenida, añadirla deja la ventana sin cambios; y añadir dos veces la misma muestra fuera de orden produce el mismo resultado que añadirla una vez.

**Validates: Requirements 8.5**

### Property 19: Los mapeos de visualización permanecen dentro de sus límites

Para cualquier valor finito y cualquier rango con mínimo menor que máximo, `valueToFraction` está en [0, 1] y es monótona no decreciente; para cualquier (x, y) y rango positivo, el desplazamiento de la burbuja tiene magnitud menor o igual que el radio y conserva la dirección del vector de entrada.

**Validates: Requirements 8.9, 9.1, 9.4**

### Property 20: Rastro relativo acotado

Para cualquier secuencia de fixes válidos, el primer punto del rastro es (0, 0), el rastro contiene como máximo 200 puntos conservando los más recientes, y la distancia euclidiana entre dos puntos consecutivos coincide con `haversineMeters` entre sus coordenadas con un error relativo menor al 1 % para distancias menores a 1 km.

**Validates: Requirements 9.5, 9.7**

### Property 21: Altura barométrica relativa

Para cualquier presión de referencia válida, `relativeAltitudeMeters(ref, ref)` es 0, para cualquier par p1 ≤ p2 la altura de p1 es mayor o igual que la de p2, y para presiones o referencias no finitas o menores o iguales a 0 devuelve lectura inválida.

**Validates: Requirements 10.1, 10.2, 10.3, 10.4, 19.3**

### Property 22: Integración angular

Para cualquier velocidad angular constante w y cualquier partición de un tiempo total T en intervalos válidos (entre 0 y 1 s), `AngleIntegrator` devuelve w por T en grados con una tolerancia de 1e-6; los intervalos negativos o mayores que 1 s no modifican el ángulo; y `TurnDetector` completa si y solo si el valor absoluto del ángulo acumulado está dentro de 90° ± 10° antes del tiempo máximo.

**Validates: Requirements 10.5, 10.6, 10.7, 11.1**

### Property 23: Rumbo, cardinal e interferencia

Para cualquier par finito (x, y), `headingDegrees` es un entero en [0, 359] y `cardinalOf` asigna el punto cardinal cuya ventana de 45° contiene el rumbo; para cualquier vector (x, y, z) `hasMagneticInterference` es verdadero si y solo si la magnitud es menor que 25 µT o mayor que 65 µT.

**Validates: Requirements 9.2, 10.8, 10.9, 10.10**

### Property 24: Normalización de ángulos idempotente

Para cualquier ángulo real finito, `normalizeDegrees` devuelve un valor en [0, 360) y aplicarla dos veces produce el mismo resultado que aplicarla una vez; el ángulo normalizado es congruente con el original módulo 360.

**Validates: Requirements 9.3, 10.11**

### Property 25: Detector de norte con interferencia

Para cualquier secuencia de lecturas del magnetómetro, `NorthDetector` completa si y solo si existe un tramo continuo de al menos 2 s con rumbo dentro de ±10° del norte y sin interferencia magnética; una lectura con interferencia o fuera del rango reinicia la retención.

**Validates: Requirements 11.2, 11.3**

### Property 26: Detector de subir un piso con suavizado

Para cualquier secuencia de presiones, `FloorClimbDetector` completa si y solo si la altura relativa suavizada con `LowPassFilter` alcanza al menos 2.5 m sobre la referencia, y una secuencia constante nunca completa el paso.

**Validates: Requirements 11.4**

### Property 27: Detector de proximidad en orden

Para cualquier secuencia de lecturas booleanas, `NearFarDetector` completa el paso "acercar" en la primera transición lejos→cerca y el paso "alejar" solo después, en la primera transición cerca→lejos posterior; coincide con un modelo de referencia basado en una lista de transiciones.

**Validates: Requirements 11.5**

### Property 28: Sugerencia de modo oscuro con retención y enfriamiento

Para cualquier secuencia de categorías de luz con marcas de tiempo, `DarkModeSuggester` emite la sugerencia de modo oscuro solo tras al menos 3 s continuos en categoría oscuro, emite la de modo claro solo tras 3 s continuos en luz intensa, y no emite una nueva sugerencia durante 60 s después de un rechazo.

**Validates: Requirements 19.4, 19.9**

### Property 29: Filtro de paso bajo

Para cualquier serie de entrada finita y `alfa` en (0, 1], `LowPassFilter` devuelve una serie de la misma longitud cuyos valores permanecen entre el mínimo y el máximo de la entrada, y con `alfa` igual a 1.0 devuelve la misma serie.

**Validates: Requirements 20.5, 20.6**

### Property 30: Filtro complementario acotado y convergente

Para cualquier muestra finita de acelerómetro, giroscopio y magnetómetro, `ComplementaryFilter` devuelve cabeceo y alabeo en [-180, 180] y rumbo en [0, 360); y para cualquier ángulo objetivo, con giroscopio en cero y acelerómetro constante, el ángulo estimado converge al ángulo calculado solo con el acelerómetro con un error menor a 0.5° tras 500 pasos de 20 ms.

**Validates: Requirements 20.1, 20.2, 20.3**

## Error Handling

| Situación | Tratamiento |
|-----------|-------------|
| Fallo de hardware en el stream | El BLoC de sensor conserva la última muestra y emite `error`. La vista muestra `FailureExplainer` con causa y acciones; el reintento envía el evento existente de reintento al mismo servicio real |
| Reanudación fallida tras segundo plano | `DemoScaffold` muestra el motivo y el indicador de suscripción inactiva; `FailureExplainer` explica la causa |
| Observación no finita | `ChallengeEngine.advance` la descarta y devuelve el mismo estado |
| Marca de tiempo anterior | `SampleWindow.append` la descarta; `ChallengeEngine` ignora observaciones con marca anterior a `lastObservationAt` |
| Presión o referencia no válida | `relativeAltitudeMeters` devuelve un resultado inválido; la vista muestra "--" y el panel muestra "Esperando datos del sensor" |
| Fix de GPS con precisión mayor a 30 m | `DistanceAccumulator` lo descarta; el panel indica "señal débil" con la clave `gpsLowAccuracy` |
| Paso agotado | El motor marca `timedOut`; la tarjeta ofrece "Reintentar paso", "Omitir" y "Reiniciar" |
| Dispositivo sin vibrador | `hasVibrator` falso deshabilita los pasos de háptica y se explica con `FailureCause.unsupported` |
| Permiso denegado | `PermissionFailure` se explica con las acciones reintentar y abrir ajustes; el flujo de permisos del spec base no cambia |
| Rastro con demasiados puntos | `TrailCubit` descarta los más antiguos al pasar de 200 |
| Texto ausente en el catálogo | No ocurre en tiempo de ejecución: `switch` exhaustivo sobre enumeraciones; una clave nueva sin texto no compila |
| Fragmento de código desfasado | La prueba arquitectónica falla con el identificador del fragmento |
| Datos sensibles en mensajes | `SecureLogger.mask` se aplica al detalle técnico y a cualquier registro; la explicación visible no usa el mensaje |

Ningún servicio propaga excepciones: los cubits trabajan con `Result` y `HardwareFailure` como el resto de la aplicación.

## Testing Strategy

### Enfoque dual

- **Pruebas de propiedades** (`glados`, mínimo 100 iteraciones por propiedad con `ExploreConfig(numRuns: 100)`) para las funciones puras de dominio y el motor: propiedades 1 a 30.
- **Pruebas de ejemplo y de widget** para la interfaz, la integración con ciclo de vida y los casos concretos.
- **Pruebas arquitectónicas y de humo** para dependencias, importaciones y fragmentos de código.

No se implementa ninguna librería de propiedades propia. Cada propiedad se implementa con una sola prueba de `glados` y lleva el comentario de etiqueta: `// Feature: interactive-hardware-demos, Property N: <título>` seguido de `// Validates: Requirements X.Y`. Los generadores se definen en `test/support/generators/learning_generators.dart` (vectores, series de lux, secuencias de fixes, marcas de tiempo no decrecientes, fallos de todos los subtipos).

### Pruebas de propiedades (test/domain/rules/learning/)

| Archivo | Propiedades |
|---------|-------------|
| `challenge_engine_properties_test.dart` | 1–5 |
| `tilt_and_peak_properties_test.dart` | 6–8 |
| `distance_properties_test.dart` | 9, 10, 20 |
| `light_classifier_properties_test.dart` | 11 (luz), 12 |
| `audio_classifier_properties_test.dart` | 11 (audio) |
| `catalog_properties_test.dart` (presentación) | 13 |
| `rate_limit_properties_test.dart` | 14 |
| `failure_rules_properties_test.dart` | 15, 16 |
| `sample_window_properties_test.dart` | 17, 18 |
| `chart_mapping_properties_test.dart` | 19 |
| `angle_heading_properties_test.dart` | 22, 23, 24, 25 |
| `altitude_proximity_properties_test.dart` | 21, 26, 27 |
| `suggestion_properties_test.dart` | 28 |
| `filters_properties_test.dart` | 29, 30 |

### Pruebas de BLoC (bloc_test + mocktail)

- `ChallengeCubit`: inicio, avance con observaciones, omitir, reintentar, reiniciar, pausa con hueco de tiempo.
- `SeriesCubit`: ingesta sin emisión cuando el limitador rechaza, `clear`, liberación en `close`.
- `TrailCubit`: desactivado por defecto, activar, límite de 200 puntos, borrado al cerrar.
- Demos migradas: se reutilizan los mocks de `test/support/mocks/` (acelerómetro, luz, giroscopio, háptica, audio, cámara, biometría, permisos) y se agregan los faltantes (GPS, magnetómetro, barómetro, proximidad, batería) solo en `test/support/mocks/`.

### Pruebas de widget y accesibilidad

- `InteractiveDemoTemplate`: orden de secciones, secciones omitidas, sin desbordamiento a 320 dp con escala de texto 2.0, foco por teclado.
- Conservación de elementos previos en demos migradas (dato crudo, selector, indicador, banner con reintento).
- `ExplanationPanel`: texto de espera, valor inusual, tamaño de fuente mínimo.
- `ChallengeCard`: anuncio semántico del cambio de estado, valor semántico de progreso en porcentaje entero, objetivos táctiles de 48 dp (`meetsGuideline(androidTapTargetGuideline)`).
- Painters: `RepaintBoundary` presente, etiqueta semántica con valor, estado vacío "Sin datos", contraste de la paleta con `contrastRatio` en tema estándar y de alto contraste.
- GPS: coordenadas ocultas por defecto, aviso de privacidad al activar el rastro, borrado al salir.

### Pruebas arquitectónicas y de humo

- `import_rules_test.dart` existente cubre pureza del dominio y aislamiento de presentación.
- `pubspec_dependencies_test.dart` se amplía para prohibir paquetes de mapas, gráficos y teselas (por ejemplo `flutter_map`, `fl_chart`, `syncfusion`, `google_maps`).
- Una prueba nueva verifica que ningún archivo bajo `lib/presentation/learning` importe `dart:io` ni `package:http`.
- `code_insight_sources_test.dart` verifica que cada fragmento aparece en su archivo de origen y falla con el identificador del fragmento.
- Una prueba verifica que cada `ComponentId` de sensor con demo interactiva tenga un tema teórico.

### Cobertura por fase

- **Fase 1**: propiedades 1–20, pruebas de widget de la plantilla y pruebas de las tres demos piloto.
- **Fase 2**: propiedades 21–27 y pruebas de las demos replicadas.
- **Fase 3 (opcional)**: propiedades 28–30 y pruebas de las mini-aplicaciones y del laboratorio.

### Por qué algunas áreas no usan propiedades

La interfaz y el dibujo no tienen una propiedad universal calculable: se prueban con ejemplos y pruebas de widget. Los servicios de hardware ya están cubiertos por el spec base y se usan solo mediante mocks en pruebas. La configuración (dependencias, importaciones) se prueba con pruebas de humo de una sola ejecución.
