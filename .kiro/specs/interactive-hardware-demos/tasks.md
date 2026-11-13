# Implementation Plan: Interactive Hardware Demos

## Overview

El plan sigue las tres fases acordadas y usa Dart/Flutter, el lenguaje del proyecto. La fase 1 construye la infraestructura reutilizable (dominio puro, ventana de muestras, gráfica, panel, plantilla) y migra tres demos piloto: acelerómetro, GPS y luz. La fase 2 replica el patrón en el resto de hardware. La fase 3 (mini-aplicaciones y laboratorio multisensor) está marcada como opcional.

Convenciones:

- La lógica de detección y conversión vive en `lib/domain/**` y no importa Flutter, plugins, `data` ni `presentation`.
- Los textos en español viven en `lib/presentation/learning/content/`.
- Las pruebas de propiedades usan `glados` con `ExploreConfig(numRuns: 100)` y la etiqueta `// Feature: interactive-hardware-demos, Property N: <título>`.
- Los mocks viven solo en `test/support/mocks/`.
- No se añaden dependencias a `pubspec.yaml`.
- Todos los textos nuevos usan `kMinFontSize` como mínimo y los controles nuevos tienen objetivo táctil de 48 dp.

## Tasks

- [ ] 1. Fase 1: dominio base de retos, ventana de muestras y mapeos
  - [-] 1.1 Crear entidades, claves y constantes del dominio
    - Crear `lib/domain/entities/learning/challenge.dart` con `StepStatus`, `StepSpec`, `ChallengeProgress` y `StepKey` (claves de la fase 1: `accelFlat`, `accelTilt`, `walk20m`, `lightCover`, `lightUncover`).
    - Crear `lib/domain/entities/learning/interpretation.dart` con `InterpretationKey`, `LightCategory`, `AudioCategory`, `Cardinal` e `Interpretation`.
    - Crear `lib/domain/entities/learning/failure_explanation.dart` con `FailureCause`, `SuggestedAction` y `FailureExplanation`.
    - Crear `lib/domain/rules/learning/learning_constants.dart` con las constantes de la tabla del diseño (umbrales, tiempos, límites).
    - _Requirements: 1.1, 1.2, 7.2, 10.14, 16.2_

  - [~] 1.2 Implementar `ChallengeEngine` y la interfaz `StepDetector`
    - Crear `lib/domain/rules/learning/challenge_engine.dart` con `StepAdvance`, `StepDetector<O>` y `ChallengeEngine<O>` (`start`, `advance`, `skip`, `retryStep`, `reset`).
    - Descartar observaciones no finitas o con marca anterior a la última observación.
    - Calcular el tiempo del paso con marcas de las muestras y descontar huecos mayores a 2 s como pausa.
    - _Requirements: 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 1.11, 14.3_

  - [~] 1.3 Escribir pruebas de propiedades del motor de retos
    - Crear `test/support/generators/learning_generators.dart` con generadores de marcas de tiempo no decrecientes y definiciones de reto sintéticas.
    - Crear `test/domain/rules/learning/challenge_engine_properties_test.dart`.
    - **Property 1: Invariante de estados del motor de retos**
    - **Property 2: Progreso acotado**
    - **Property 3: Agotamiento por tiempo**
    - **Property 4: Determinismo y reinicio**
    - **Property 5: Observaciones no finitas se ignoran**
    - **Validates: Requirements 1.2, 1.3, 1.4, 1.5, 1.6, 1.7, 1.8, 1.9, 1.10, 1.11, 14.3**

  - [~] 1.4 Implementar `SampleWindow`
    - Crear `lib/domain/entities/learning/sample_window.dart` con `TimedValue<T>` y `SampleWindow<T>` (10 s, 600 muestras, descarte de muestras fuera de orden, campo `version`).
    - _Requirements: 8.2, 8.3, 8.4, 8.5, 14.7_

  - [~] 1.5 Escribir pruebas de propiedades de la ventana de muestras
    - Crear `test/domain/rules/learning/sample_window_properties_test.dart`.
    - **Property 17: Invariantes de la ventana de muestras**
    - **Property 18: Las muestras fuera de orden se descartan**
    - **Validates: Requirements 8.2, 8.3, 8.4, 8.5, 14.7**

  - [~] 1.6 Implementar los mapeos de visualización
    - Crear `lib/domain/rules/learning/chart_mapping.dart` con `valueToFraction` y `bubbleRadiusFraction`, reutilizando `indicatorOffset` de `sensor_display.dart`.
    - _Requirements: 8.9, 9.1, 9.4_

  - [~] 1.7 Escribir pruebas de propiedades de los mapeos
    - Crear `test/domain/rules/learning/chart_mapping_properties_test.dart`.
    - **Property 19: Los mapeos de visualización permanecen dentro de sus límites**
    - **Validates: Requirements 8.9, 9.1, 9.4**

- [ ] 2. Fase 1: reglas puras de los pilotos (acelerómetro, GPS, luz)
  - [~] 2.1 Implementar reglas del acelerómetro
    - Crear `lib/domain/rules/learning/tilt_rules.dart` con `tiltAngleDegrees`, `classifyAccelPose`, `FlatDetector` y `TiltDetector`.
    - Crear `lib/domain/rules/learning/peak_rules.dart` con `PeakCounter` (sacudida y pasos con intervalo mínimo).
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

  - [~] 2.2 Escribir pruebas de propiedades del acelerómetro
    - Crear `test/domain/rules/learning/tilt_and_peak_properties_test.dart`.
    - **Property 6: Ángulo de inclinación acotado e invariante**
    - **Property 7: Detectores plano e inclinación con retención**
    - **Property 8: Contador de picos coherente con un modelo de referencia**
    - **Validates: Requirements 2.1, 2.2, 2.3, 2.4, 2.5, 19.1**

  - [~] 2.3 Implementar reglas de distancia y rastro
    - Crear `lib/domain/rules/learning/distance_rules.dart` con `haversineMeters`, `DistanceAccumulator` y `WalkDetector`.
    - Crear `lib/domain/rules/learning/trail_rules.dart` con `projectToMeters` y `RelativeTrail` (máximo 200 puntos, primer punto en el origen).
    - Garantizar que ningún estado público contenga latitud ni longitud absolutas.
    - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 3.8, 9.5, 9.7, 17.3_

  - [~] 2.4 Escribir pruebas de propiedades de distancia y rastro
    - Crear `test/domain/rules/learning/distance_properties_test.dart`.
    - **Property 9: Haversine es una distancia válida**
    - **Property 10: Acumulación de distancia con filtro de precisión**
    - **Property 20: Rastro relativo acotado**
    - **Validates: Requirements 3.1, 3.2, 3.3, 3.4, 3.5, 9.5, 9.7**

  - [~] 2.5 Implementar reglas de luz
    - Crear `lib/domain/rules/learning/light_rules.dart` con `classifyLux` (resultado inválido para valores negativos o no finitos), `CoverDetector` y `UncoverDetector`.
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

  - [~] 2.6 Escribir pruebas de propiedades de luz
    - Crear `test/domain/rules/learning/light_classifier_properties_test.dart`.
    - **Property 11: Clasificadores de escala totales y monótonos** (parte de luz)
    - **Property 12: Detectores de tapar y destapar**
    - **Validates: Requirements 4.1, 4.2, 4.3, 4.4, 4.5**

  - [~] 2.7 Implementar interpretaciones y explicación de fallos
    - Crear `lib/domain/rules/learning/interpretation_rules.dart` con `interpretAccel`, `interpretLux` e `interpretGps` (devuelven `Interpretation` con clave, valores y marca de valor inusual).
    - Crear `lib/domain/rules/learning/failure_rules.dart` con `explainFailure` para todos los subtipos de `HardwareFailure`.
    - _Requirements: 5.1, 5.2, 5.3, 5.6, 7.1, 7.2, 7.3, 7.4, 7.5_

  - [~] 2.8 Escribir pruebas de propiedades del explicador de fallos
    - Crear `test/domain/rules/learning/failure_rules_properties_test.dart` con generadores de fallos de todos los subtipos y mensajes con datos sensibles.
    - **Property 15: El explicador de fallos es total y distingue subtipos**
    - **Property 16: El detalle técnico visible no contiene datos sensibles**
    - **Validates: Requirements 7.1, 7.2, 7.3, 7.4, 7.5, 7.8, 17.2**

  - [~] 2.9 Crear el catálogo de retos de la fase 1
    - Crear `lib/domain/rules/learning/challenge_catalog.dart` con las definiciones de acelerómetro (plano, inclinar), GPS (caminar 20 m) y luz (tapar, destapar) como datos.
    - _Requirements: 2.1, 2.2, 3.5, 4.4, 4.5_

- [ ] 3. Fase 1: infraestructura de presentación
  - [~] 3.1 Crear el catálogo de textos en español
    - Crear `lib/presentation/learning/content/learning_texts.dart` con `LearningTexts` (instrucciones de paso, interpretaciones, rangos, unidades, causas y acciones de fallo, avisos), usando `switch` exhaustivo sobre las enumeraciones.
    - Redactar cada instrucción de paso como una sola acción en español claro.
    - _Requirements: 15.9, 16.1, 16.2, 16.4, 16.5_

  - [~] 3.2 Escribir la prueba de propiedades del catálogo de textos
    - Crear `test/presentation/learning/catalog_properties_test.dart`.
    - **Property 13: Interpretación total y catálogo completo**
    - **Validates: Requirements 5.1, 5.2, 5.3, 16.1, 16.2, 16.3**

  - [~] 3.3 Implementar la gráfica viva y la paleta de visualización
    - Crear `lib/presentation/learning/theme/viz_palette.dart` con colores y patrones de trazo por serie, apoyada en `contrastRatio`.
    - Crear `lib/presentation/learning/painters/live_chart_painter.dart`, `widgets/live_chart.dart` y `widgets/legend.dart` con `RepaintBoundary`, `Semantics` (resumen cada 1 s como máximo), estado vacío "Sin datos" y `shouldRepaint` por `version`.
    - Respetar `MediaQuery.disableAnimations`.
    - _Requirements: 8.1, 8.9, 8.10, 8.11, 9.9, 9.10, 9.11, 9.12, 9.13, 14.8, 15.5, 15.6, 15.8_

  - [~] 3.4 Implementar `SeriesCubit`
    - Crear `lib/presentation/learning/bloc/series_cubit.dart` con ingesta continua en `SampleWindow`, emisión limitada a 15 por segundo mediante `UiRateLimiter`, `clear` y liberación en `close`.
    - _Requirements: 8.2, 8.6, 8.7, 8.8, 8.12, 14.5, 14.6_

  - [~] 3.5 Escribir pruebas del limitador y de `SeriesCubit`
    - Crear `test/core/rate/rate_limit_properties_test.dart` con la propiedad del limitador a 1 y 15 por segundo.
    - Crear `test/presentation/learning/series_cubit_test.dart` con `bloc_test`.
    - **Property 14: El limitador acota las emisiones por segundo**
    - **Validates: Requirements 5.4, 8.6, 8.7, 8.8, 8.12, 9.9, 9.10, 14.6**

  - [~] 3.6 Implementar `ChallengeCubit`
    - Crear `lib/presentation/learning/bloc/challenge_cubit.dart` con `observe`, `skip`, `retryStep` y `reset` sobre `ChallengeEngine<O>`.
    - _Requirements: 1.2, 1.3, 1.4, 1.6, 1.7, 1.8, 14.3_

  - [~] 3.7 Escribir pruebas de `ChallengeCubit`
    - Crear `test/presentation/learning/challenge_cubit_test.dart` con `bloc_test` y `mocktail`: inicio, avance, omitir, reintentar, reiniciar y hueco por pausa.
    - _Requirements: 1.2, 1.3, 1.6, 1.7, 1.8, 14.3_

  - [~] 3.8 Implementar los widgets explicativos y de reto
    - Crear `widgets/explanation_panel.dart` ("¿Qué estoy viendo?", texto de espera, valor inusual, anuncio en vivo máximo una vez por segundo).
    - Crear `widgets/code_insight_card.dart` y `content/code_insights.dart` (fragmento real con archivo de origen, texto seleccionable, desplazamiento horizontal, etiqueta semántica, botón "Ver teoría").
    - Crear `widgets/failure_explainer.dart` (causa, acciones, detalle técnico plegable enmascarado con `SecureLogger.mask`, botón de reintento de 48 dp).
    - Crear `widgets/challenge_card.dart` (pasos, progreso semántico en porcentaje entero, anuncio de cambio de estado, botones Iniciar, Omitir, Reintentar, Reiniciar).
    - Incluir fragmentos de la fase 1 para acelerómetro, GPS y luz.
    - _Requirements: 5.1, 5.2, 5.4, 5.5, 5.6, 5.7, 6.1, 6.2, 6.3, 6.4, 7.1, 7.4, 7.5, 7.6, 7.7, 7.8, 15.1, 15.2, 15.3, 15.4, 15.7_

  - [~] 3.9 Implementar `InteractiveDemoTemplate`
    - Crear `lib/presentation/learning/widgets/interactive_demo_template.dart` con las secciones opcionales en el orden definido, dentro de `DemoScaffold`, con desplazamiento único y sin desbordamiento hasta 320 dp con escala de texto 2.0.
    - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5, 15.7_

  - [~] 3.10 Escribir pruebas de widget de la plantilla y los widgets explicativos
    - Crear `test/presentation/learning/interactive_demo_template_test.dart` y `test/presentation/learning/learning_widgets_test.dart`.
    - Verificar orden de secciones, secciones omitidas, `RepaintBoundary`, semántica, fuente mínima, objetivos táctiles y navegación por teclado.
    - _Requirements: 5.4, 5.5, 5.7, 6.2, 6.4, 7.6, 7.7, 8.11, 13.1, 13.3, 13.4, 13.5, 14.8, 15.1, 15.2, 15.3, 15.4, 15.7_

  - [~] 3.11 Añadir temas teóricos de la fase 1
    - Editar `lib/presentation/theory/theory_content.dart` para añadir temas de acelerómetro, GPS y luz (resumen, fragmento y `relatedDemo`), de modo que `topicForDemo` los resuelva.
    - _Requirements: 6.3, 6.7_

  - [~] 3.12 Escribir la prueba de fragmentos de código reales
    - Crear `test/architecture/code_insight_sources_test.dart`: para cada fragmento de `code_insights.dart`, leer su archivo de origen, normalizar espacios y comprobar que lo contiene; fallar con el identificador del fragmento.
    - Verificar que cada demo interactiva tiene tema teórico.
    - _Requirements: 6.5, 6.6, 6.7_

- [ ] 4. Fase 1: migrar las demos piloto
  - [~] 4.1 Migrar la demo de acelerómetro
    - Crear `painters/bubble_level_painter.dart` y `widgets/bubble_level.dart` (burbuja con ángulo en grados).
    - Migrar `lib/presentation/demos/accelerometer/view/accelerometer_view.dart` a `InteractiveDemoTemplate`: dato crudo, nivel burbuja, gráfica X/Y/Z de 10 s, panel explicativo, reto plano→inclinar, selector de frecuencia, explicador de fallos con reintento y bloque de código.
    - Conectar la vista con `ChallengeCubit`, `SeriesCubit` y el `AccelerometerBloc` existente mediante `BlocListener`.
    - _Requirements: 2.6, 5.1, 8.1, 9.1, 13.6, 13.7, 13.8, 14.1, 14.2, 14.4, 14.5_

  - [~] 4.2 Migrar la demo de GPS
    - Crear `bloc/trail_cubit.dart`, `painters/trail_painter.dart` y `widgets/trail_view.dart` (rastro relativo, desactivado por defecto, aviso de privacidad, escala en metros, botón de borrar).
    - Migrar `lib/presentation/demos/gps/view/gps_view.dart`: ocultar coordenadas por defecto, mostrar distancia acumulada y precisión, reto "caminar 20 metros" con filtro de distancia de 5 m, panel explicativo y bloque de código.
    - Registrar el borrado del rastro en `lib/app/demo_data_deleters.dart` y descartarlo en `onDispose`.
    - _Requirements: 3.6, 3.7, 3.8, 9.5, 9.6, 9.7, 9.8, 13.6, 13.7, 17.1, 17.3, 17.4, 17.5, 17.6_

  - [~] 4.3 Migrar la demo de luz
    - Crear `painters/level_meter_painter.dart` y `widgets/level_meter.dart` (barra con categoría y valor en texto).
    - Migrar `lib/presentation/demos/light/view/light_view.dart`: medidor, gráfica de 10 s, panel explicativo, reto tapar→destapar con anuncio de categoría, selector de frecuencia, explicador de fallos y bloque de código.
    - _Requirements: 4.6, 5.1, 9.4, 9.12, 13.6, 13.7_

  - [~] 4.4 Escribir pruebas de las demos piloto
    - Crear pruebas de widget y de accesibilidad para acelerómetro, GPS y luz usando los mocks de `test/support/mocks/` y creando solo en esa carpeta el mock de GPS que falte.
    - Verificar conservación del dato crudo, selector, indicador y banner con reintento; coordenadas ocultas por defecto; aviso de privacidad; pausa y reanudación con `LifecycleCoordinator`.
    - _Requirements: 2.6, 3.6, 3.7, 4.6, 9.6, 9.13, 13.7, 14.1, 14.2, 14.4, 14.5, 15.1, 15.2, 15.3, 17.1, 17.4, 17.5, 18.8_

  - [~] 4.5 Ampliar las pruebas arquitectónicas
    - Ampliar `test/architecture/pubspec_dependencies_test.dart` para prohibir paquetes de mapas, gráficos y teselas.
    - Añadir una prueba que verifique que `lib/presentation/learning` no importa `dart:io` ni `package:http`.
    - _Requirements: 8.1, 9.8, 17.7, 17.8, 18.2, 18.3_

- [~] 5. Checkpoint de la fase 1
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 6. Fase 2: reglas puras del resto de hardware
  - [~] 6.1 Implementar reglas de ángulo y rumbo
    - Crear `lib/domain/rules/learning/angle_rules.dart` con `normalizeDegrees`, `AngleIntegrator` y `TurnDetector`.
    - Crear `lib/domain/rules/learning/heading_rules.dart` con `headingDegrees`, `cardinalOf`, `hasMagneticInterference` y `NorthDetector`.
    - _Requirements: 10.5, 10.6, 10.7, 10.8, 10.9, 10.10, 10.11, 11.1, 11.2, 11.3_

  - [~] 6.2 Escribir pruebas de propiedades de ángulo y rumbo
    - Crear `test/domain/rules/learning/angle_heading_properties_test.dart`.
    - **Property 22: Integración angular**
    - **Property 23: Rumbo, cardinal e interferencia**
    - **Property 24: Normalización de ángulos idempotente**
    - **Property 25: Detector de norte con interferencia**
    - **Validates: Requirements 9.2, 9.3, 10.5, 10.6, 10.7, 10.8, 10.9, 10.10, 10.11, 11.1, 11.2, 11.3**

  - [~] 6.3 Implementar reglas de altura, filtro de paso bajo y proximidad
    - Crear `lib/domain/rules/learning/altitude_rules.dart` con `relativeAltitudeMeters` y `FloorClimbDetector`.
    - Crear `lib/domain/rules/learning/filters.dart` con `LowPassFilter`.
    - Crear `lib/domain/rules/learning/proximity_rules.dart` con `NearFarDetector`.
    - _Requirements: 10.1, 10.2, 10.3, 10.4, 11.4, 11.5_

  - [~] 6.4 Escribir pruebas de propiedades de altura y proximidad
    - Crear `test/domain/rules/learning/altitude_proximity_properties_test.dart`.
    - **Property 21: Altura barométrica relativa**
    - **Property 26: Detector de subir un piso con suavizado**
    - **Property 27: Detector de proximidad en orden**
    - **Validates: Requirements 10.1, 10.2, 10.3, 10.4, 11.4, 11.5, 19.3**

  - [~] 6.5 Implementar reglas de audio
    - Crear `lib/domain/rules/learning/audio_rules.dart` con `classifyDecibels` y `QuietThenSpeakDetector`.
    - _Requirements: 10.12, 12.1_

  - [~] 6.6 Escribir pruebas de propiedades de audio
    - Crear `test/domain/rules/learning/audio_classifier_properties_test.dart`.
    - **Property 11: Clasificadores de escala totales y monótonos** (parte de audio)
    - **Validates: Requirements 10.12**

  - [~] 6.7 Extender interpretaciones, catálogo de retos y textos de la fase 2
    - Añadir claves a `StepKey` e `InterpretationKey` y las funciones `interpretGyro`, `interpretMag`, `interpretBaro`, `interpretProximity` e `interpretAudio` en `interpretation_rules.dart`.
    - Añadir las definiciones de giroscopio, magnetómetro, barómetro, proximidad, háptica, audio, batería, cámara y biometría en `challenge_catalog.dart`.
    - Añadir los textos correspondientes en `learning_texts.dart`.
    - _Requirements: 5.1, 5.2, 5.3, 11.1, 11.2, 11.4, 11.5, 11.6, 12.1, 12.2, 12.3, 16.1, 16.3_

- [ ] 7. Fase 2: replicar el patrón en las demos
  - [~] 7.1 Implementar brújula y rotación del teléfono
    - Crear `painters/compass_painter.dart`, `widgets/compass_dial.dart`, `painters/rotation_painter.dart` y `widgets/phone_rotation.dart` con rumbo en grados enteros, punto cardinal, aviso textual de interferencia y semántica.
    - _Requirements: 9.2, 9.3, 9.10, 9.12, 11.3_

  - [~] 7.2 Migrar la demo de giroscopio
    - Migrar `lib/presentation/demos/gyroscope/view/gyroscope_view.dart`: rotación del teléfono, gráfica de 10 s, panel, reto "girar 90°" con integración angular y bloque de código.
    - _Requirements: 9.3, 11.1, 13.6, 13.7_

  - [~] 7.3 Migrar la demo de magnetómetro
    - Migrar `lib/presentation/demos/magnetometer/view/magnetometer_view.dart`: brújula, aviso de interferencia, gráfica, panel, reto "apuntar al norte" y bloque de código.
    - _Requirements: 9.2, 11.2, 11.3, 13.6, 13.7_

  - [~] 7.4 Migrar la demo de barómetro
    - Migrar `lib/presentation/demos/barometer/view/barometer_view.dart`: presión en hPa, altura relativa en metros, gráfica, panel, reto "subir un piso" y muestra de diferencia de presión y altura al completar.
    - _Requirements: 10.1, 11.4, 11.8, 13.6, 13.7_

  - [~] 7.5 Migrar la demo de proximidad
    - Migrar `lib/presentation/demos/proximity/view/proximity_view.dart`: estado cerca/lejos en texto y forma, panel y reto "acercar y alejar la mano".
    - _Requirements: 11.5, 13.6, 13.7_

  - [~] 7.6 Migrar la demo de háptica
    - Migrar `lib/presentation/demos/haptics/view/haptics_view.dart` y extender `haptics_cubit.dart`: reto "comparar intensidades", deshabilitar pasos sin vibrador con explicación en lenguaje claro.
    - _Requirements: 11.6, 11.7, 13.6, 13.7_

  - [~] 7.7 Migrar la demo de audio
    - Migrar `lib/presentation/demos/audio/view/audio_view.dart`: medidor de nivel en dB con categoría, gráfica, panel y reto "silencio → hablar", sin guardar ni mostrar el contenido grabado.
    - _Requirements: 9.4, 12.1, 12.5, 12.6, 13.6, 13.7_

  - [~] 7.8 Migrar las demos de batería, cámara y biometría
    - Migrar `battery_view.dart`, `camera_view.dart` y `biometric_view.dart` con retos basados en el resultado tipado del servicio y `FailureExplainer`.
    - Conservar el flujo de permisos con diálogo de justificación.
    - _Requirements: 12.2, 12.3, 12.4, 12.5, 12.6, 13.6, 13.7_

  - [~] 7.9 Añadir temas teóricos y fragmentos de la fase 2
    - Editar `theory_content.dart` con temas de giroscopio, magnetómetro, barómetro, proximidad, háptica, audio, batería, cámara y biometría.
    - Editar `code_insights.dart` con los fragmentos reales correspondientes y su archivo de origen.
    - _Requirements: 6.1, 6.3, 6.5, 6.7_

  - [~] 7.10 Escribir pruebas de las demos de la fase 2
    - Crear pruebas de widget y de accesibilidad por demo con mocks existentes y los mocks faltantes (magnetómetro, barómetro, proximidad, batería) creados solo en `test/support/mocks/`.
    - Ampliar `test/architecture/code_insight_sources_test.dart` a los fragmentos nuevos.
    - _Requirements: 9.2, 9.3, 11.3, 11.7, 11.8, 12.4, 12.5, 13.7, 15.1, 15.2, 15.3, 18.7, 18.8_

- [~] 8. Checkpoint de la fase 2
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 9. Fase 3 (opcional): reglas puras de mini-aplicaciones y laboratorio
  - [~] 9.1 Implementar el filtro complementario
    - Añadir `ComplementaryFilter` a `lib/domain/rules/learning/filters.dart` con salida acotada (cabeceo y alabeo en [-180, 180], rumbo en [0, 360)).
    - _Requirements: 20.1, 20.2, 20.3_

  - [~] 9.2 Escribir pruebas de propiedades de los filtros
    - Crear `test/domain/rules/learning/filters_properties_test.dart`.
    - **Property 29: Filtro de paso bajo**
    - **Property 30: Filtro complementario acotado y convergente**
    - **Validates: Requirements 20.1, 20.2, 20.3, 20.5, 20.6**

  - [~] 9.3 Implementar el sugeridor de modo oscuro
    - Crear `lib/domain/rules/learning/suggestion_rules.dart` con `DarkModeSuggester` (retención de 3 s y enfriamiento de 60 s tras rechazo).
    - _Requirements: 19.4, 19.9_

  - [~] 9.4 Escribir pruebas de propiedades del sugeridor
    - Crear `test/domain/rules/learning/suggestion_properties_test.dart`.
    - **Property 28: Sugerencia de modo oscuro con retención y enfriamiento**
    - **Validates: Requirements 19.4, 19.9**

- [ ] 10. Fase 3 (opcional): mini-aplicaciones
  - [~] 10.1 Mini-aplicación de sacudida y pasos
    - Crear `lib/presentation/learning/mini_apps/shake_steps_mini_app.dart` con `PeakCounter` y contador visible con etiqueta semántica.
    - _Requirements: 19.1, 19.7, 19.8_

  - [~] 10.2 Mini-aplicación de nivel de burbuja
    - Crear `mini_apps/bubble_level_mini_app.dart` con indicador textual "nivelado" para inclinación menor a 1°.
    - _Requirements: 19.2, 19.7, 19.8_

  - [~] 10.3 Mini-aplicación de altímetro relativo
    - Crear `mini_apps/relative_altimeter_mini_app.dart` con botón "Fijar referencia".
    - _Requirements: 19.3, 19.7, 19.8_

  - [~] 10.4 Mini-aplicación de sugerencia de modo oscuro
    - Crear `mini_apps/dark_mode_suggestion_mini_app.dart` que sugiere sin cambiar el tema y respeta el enfriamiento de 60 s.
    - _Requirements: 19.4, 19.7, 19.8, 19.9_

  - [~] 10.5 Mini-aplicación de medidor de decibelios
    - Crear `mini_apps/decibel_meter_mini_app.dart` con `LevelMeter` y categoría.
    - _Requirements: 19.5, 19.7, 19.8_

  - [~] 10.6 Mini-aplicación de brújula
    - Crear `mini_apps/compass_mini_app.dart` con rumbo, punto cardinal y aviso de interferencia.
    - _Requirements: 19.6, 19.7, 19.8_

  - [~] 10.7 Registrar las mini-aplicaciones y probarlas
    - Registrar rutas en `lib/app/demo_pages.dart` y `lib/app/app_router.dart` como acceso desde cada demo.
    - Crear pruebas de widget y de accesibilidad de las mini-aplicaciones.
    - _Requirements: 19.1, 19.2, 19.3, 19.4, 19.5, 19.6, 19.8_

- [ ] 11. Fase 3 (opcional): laboratorio multisensor
  - [~] 11.1 Implementar el laboratorio de orientación
    - Crear `lib/presentation/learning/lab/lab_cubit.dart` y `lab_view.dart` que combinan acelerómetro, giroscopio y magnetómetro con `ComplementaryFilter`, pausa por ciclo de vida y orientación parcial cuando falte un sensor.
    - _Requirements: 20.1, 20.8, 20.10_

  - [~] 11.2 Añadir la comparación de datos crudos y filtrados
    - Extender `lab_view.dart` con una `LiveChart` de serie cruda y filtrada y un control de `alfa` entre 0.05 y 1.0.
    - _Requirements: 20.4_

  - [~] 11.3 Extender el selector de frecuencia a todos los sensores
    - Añadir `SensorRateSelector` a las demos de magnetómetro, barómetro y giroscopio que aún no lo muestren, conservando `restartable`.
    - _Requirements: 20.7_

  - [~] 11.4 Implementar la tarjeta de datos curiosos
    - Crear `content/curiosities.dart` y `widgets/curiosities_card.dart` con precisión típica, límites y una curiosidad en español por hardware, y conectarla a la plantilla.
    - _Requirements: 20.9_

  - [~] 11.5 Escribir pruebas del laboratorio
    - Crear pruebas de `LabCubit` con `bloc_test` (sensor no disponible, pausa y reanudación) y pruebas de widget de la comparación cruda/filtrada y de la tarjeta de curiosidades.
    - _Requirements: 20.4, 20.7, 20.8, 20.9, 20.10_

- [~] 12. Checkpoint final
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Las tareas marcadas con `*` son opcionales y pueden omitirse para un MVP más rápido. Toda la fase 3 es opcional.
- Cada tarea referencia requisitos concretos para trazabilidad.
- Los checkpoints validan cada fase antes de empezar la siguiente.
- Las pruebas de propiedades validan propiedades universales de las funciones puras; las pruebas de widget y de BLoC validan ejemplos y casos límite.
- El dominio no importa Flutter, plugins, `data` ni `presentation`; las pruebas arquitectónicas existentes lo verifican.

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1.1"] },
    { "id": 1, "tasks": ["1.2", "1.4", "1.6", "3.1"] },
    { "id": 2, "tasks": ["1.3", "2.1", "2.3", "2.5", "3.3", "3.4", "3.6"] },
    { "id": 3, "tasks": ["1.5", "1.7", "2.2", "2.4", "2.6", "2.7", "2.9", "3.5", "3.7", "3.11"] },
    { "id": 4, "tasks": ["2.8", "3.2", "3.8"] },
    { "id": 5, "tasks": ["3.9", "3.12"] },
    { "id": 6, "tasks": ["3.10", "4.1", "4.2", "4.3"] },
    { "id": 7, "tasks": ["4.4", "4.5"] },
    { "id": 8, "tasks": ["6.1", "6.3", "6.5"] },
    { "id": 9, "tasks": ["6.2", "6.4", "6.6", "6.7"] },
    { "id": 10, "tasks": ["7.1", "7.9"] },
    { "id": 11, "tasks": ["7.2", "7.3", "7.4", "7.5", "7.6", "7.7", "7.8"] },
    { "id": 12, "tasks": ["7.10"] },
    { "id": 13, "tasks": ["9.1", "9.3"] },
    { "id": 14, "tasks": ["9.2", "9.4", "10.1", "10.2", "10.3", "10.4", "10.5", "10.6", "11.1", "11.3", "11.4"] },
    { "id": 15, "tasks": ["10.7", "11.2"] },
    { "id": 16, "tasks": ["11.5"] }
  ]
}
```
