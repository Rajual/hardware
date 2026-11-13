# Requirements Document

## Introduction

Interactive Hardware Demos amplía la aplicación Native Hardware Showcase (spec base: `.kiro/specs/native-hardware-showcase-app`) para que cada demo de hardware sea más dinámica y explicativa. Hoy las demos de `lib/presentation/demos/*` muestran el dato crudo (por ejemplo X, Y, Z del acelerómetro con un indicador), un selector de frecuencia y un banner de error con reintento. Esta funcionalidad añade cinco capacidades:

1. **Retos guiados ("Pruébalo")**: pasos que se completan solos cuando el sensor detecta la acción.
2. **Visualización viva** dibujada con `CustomPaint`, sin paquetes externos.
3. **Explicación en contexto**: panel "¿Qué estoy viendo?", bloque "Cómo lo hace el código" y explicación en lenguaje claro de los fallos.
4. **Mini-aplicaciones por hardware** (fase 3, opcional).
5. **Laboratorio multisensor** (fase 3).

Las demos usan únicamente hardware real; los mocks viven en `test/support/mocks/`. La lógica de detección y las conversiones son funciones puras de dominio, comprobables con pruebas de propiedades (`glados`). La entrega se divide en tres fases:

- **Fase 1**: infraestructura reutilizable (modelo de reto, panel explicativo, gráfica en tiempo real, plantilla de demo) y tres demos piloto: acelerómetro, GPS y sensor de luz.
- **Fase 2**: replicación a giroscopio, magnetómetro, barómetro, proximidad, háptica, audio, batería, cámara y biometría.
- **Fase 3** (opcional): mini-aplicaciones y laboratorio multisensor.

## Supuestos

Decisiones de alcance tomadas por el equipo de especificación. Pueden revisarse antes de implementar.

- **S1**: Los detectores de retos consumen las muestras que ya entrega el BLoC de cada demo tras el `UiRateLimiter` (máximo 30 por segundo). No abren suscripciones propias al hardware.
- **S2**: Los umbrales numéricos de este documento son valores por defecto. Se definen como constantes con nombre en la capa de dominio y pueden ajustarse sin cambiar los requisitos.
- **S3**: Un metro de altura equivale a 0.12 hPa cerca del nivel del mar; un piso mide 3.0 m. La conversión presión→altura usa la fórmula barométrica internacional con presión de referencia tomada de la primera lectura válida (altitud relativa, no absoluta).
- **S4**: Categorías de luz: menos de 10 lx es "oscuro"; de 10 lx a menos de 1000 lx es "interior"; 1000 lx o más es "luz intensa o sol".
- **S5**: En háptica, el "detector" de cada paso es el resultado correcto del `HapticsService` más la confirmación del usuario, porque ningún sensor mide la vibración percibida.
- **S6**: En batería, cámara y biometría, el "detector" de un reto es el resultado tipado del servicio (cambio de `BatteryChargeState`, captura completada, autenticación resuelta).
- **S7**: El rastro de GPS es relativo (metros desde el primer punto válido), solo existe en memoria, está desactivado por defecto y no se registra, persiste ni envía.
- **S8**: Las coordenadas absolutas nunca se muestran por defecto. Las demos de GPS conservan su comportamiento actual para el opt-in de coordenadas.
- **S9**: Los enlaces "a la teoría" abren la `Seccion_Teorica` existente. Se añaden temas teóricos de sensores si el componente no tiene uno propio.
- **S10**: Los fragmentos del bloque "Cómo lo hace el código" son copias fieles de código real de `lib/`. Una prueba automática verifica que cada fragmento siga existiendo en su archivo fuente.
- **S11**: La fase 3 se marca como tareas opcionales y no bloquea la entrega de las fases 1 y 2.
- **S12**: No se añaden dependencias nuevas. Las gráficas, la brújula, el nivel y el rastro se dibujan con `CustomPaint` de Flutter.
- **S13**: La orientación del laboratorio multisensor usa un filtro complementario sencillo. No pretende igualar la fusión de sensores nativa del sistema operativo.
- **S14**: La Ventana_Muestras retiene un máximo de 10 s y un máximo de 600 muestras por serie. El límite de 600 protege la memoria cuando la frecuencia de entrada es alta.

## Glossary

- **Showcase_App**: Aplicación Flutter descrita en el spec base.
- **Demo**: Pantalla interactiva de `lib/presentation/demos/*` que ejercita un componente de hardware.
- **Demo_Interactiva**: Demo que incorpora retos guiados, visualización viva y explicación en contexto.
- **Plantilla_Demo**: Widget reutilizable que organiza las secciones de una Demo_Interactiva dentro de `DemoScaffold`.
- **DemoScaffold**: Envoltorio común de las demos definido en `lib/presentation/widgets/demo_scaffold.dart`.
- **Reto_Guiado**: Secuencia ordenada de Pasos_Reto que el usuario realiza con el dispositivo.
- **Paso_Reto**: Un paso de un Reto_Guiado con instrucción, condición de detección y tiempo máximo.
- **Estado_Reto**: Uno de: pendiente, en curso, completado, agotado (tiempo máximo superado), omitido.
- **Detector_Reto**: Función pura de dominio que recibe observaciones y devuelve el avance de un Paso_Reto.
- **Motor_Retos**: Componente de dominio que aplica un Detector_Reto a un flujo de observaciones y calcula el Estado_Reto.
- **Observacion**: Valor derivado de una o varias muestras del sensor (por ejemplo ángulo de inclinación o distancia acumulada) que consume un Detector_Reto.
- **Funcion_Pura_Dominio**: Función de `lib/domain` sin efectos laterales, sin reloj real y sin importar Flutter, plugins, `data` ni `presentation`.
- **Panel_Explicativo**: Panel "¿Qué estoy viendo?" que traduce el valor actual a lenguaje claro, con unidad y rango normal.
- **Bloque_Codigo**: Sección "Cómo lo hace el código" con un fragmento real y un enlace a la Seccion_Teorica.
- **Seccion_Teorica**: Sección informativa existente (`lib/presentation/theory`).
- **Catalogo_Textos**: Conjunto centralizado de textos explicativos en español, bajo `lib/presentation/learning/content/`.
- **Explicador_Fallos**: Componente que convierte un `HardwareFailure` en una explicación en lenguaje claro con causa probable y acción sugerida.
- **HardwareFailure**: Fallo tipado de hardware definido en `lib/domain/failures/hardware_failure.dart`.
- **Visualizacion_Viva**: Dibujo animado con `CustomPaint` que refleja el dato del sensor en tiempo real.
- **Grafica_Viva**: Visualizacion_Viva que traza los últimos 10 s de uno o más ejes.
- **Ventana_Muestras**: Estructura de dominio que retiene muestras con marca de tiempo y descarta las anteriores a 10 s respecto de la muestra más reciente.
- **Nivel_Burbuja**: Visualizacion_Viva de inclinación en dos ejes.
- **Brujula**: Visualizacion_Viva del rumbo respecto del norte magnético.
- **Rotacion_Telefono**: Visualizacion_Viva que muestra la rotación acumulada del teléfono a partir del giroscopio.
- **Medidor_Nivel**: Visualizacion_Viva de barra para un valor escalar (audio en dB, luz en lux).
- **Rastro_GPS**: Visualizacion_Viva de la trayectoria relativa en metros, sin mapa ni servicios externos.
- **UiRateLimiter**: Limitador de frecuencia de emisión hacia la interfaz (`lib/core/rate/ui_rate_limiter.dart`).
- **Limitador_Repintado**: Instancia de UiRateLimiter usada por una Visualizacion_Viva para acotar los redibujados.
- **LifecycleCoordinator**: Coordinador del ciclo de vida que pausa y reanuda suscripciones (`lib/core/lifecycle`).
- **Mini_Aplicacion**: Utilidad pequeña construida sobre un hardware (contador de pasos, nivel, altímetro relativo, etc.).
- **Laboratorio_Multisensor**: Pantalla que combina varios sensores para mostrar orientación y comparar datos crudos con filtrados.
- **Filtro_Paso_Bajo**: Filtro exponencial `y[n] = y[n-1] + alfa * (x[n] - y[n-1])` con `alfa` en (0, 1].
- **Filtro_Complementario**: Combinación de la integración del giroscopio con la referencia del acelerómetro y el magnetómetro.
- **Tarjeta_Curiosidades**: Tarjeta con datos curiosos de un hardware: precisión típica y límites.
- **Dato_Sensible**: Coordenadas precisas, datos biométricos, SSID, direcciones IP, contenido NFC, audio grabado e identificadores de dispositivo.
- **SecureLogger**: Registro seguro que enmascara Datos_Sensibles (`lib/core/logging/secure_logger.dart`).
- **kMinFontSize**: Tamaño mínimo de fuente de la aplicación (18).
- **Objetivo_Tactil**: Área interactiva de al menos 48 dp por 48 dp.
- **Tema_Alto_Contraste**: Tema de la aplicación con relación de contraste mínima de 7.0:1 para texto.

## Requirements

### Requirement 1: Modelo de reto guiado y motor de retos

**User Story:** Como desarrollador que presenta la app, quiero un modelo de reto reutilizable cuyo avance dependa solo de lo que mide el sensor, para que cada demo pueda ofrecer un "Pruébalo" coherente.

#### Acceptance Criteria

1. THE Motor_Retos SHALL representar cada Reto_Guiado como una lista ordenada de al menos un Paso_Reto, donde cada Paso_Reto define una instrucción, una condición de detección y un tiempo máximo en segundos.
2. WHEN un Reto_Guiado se inicia, THE Motor_Retos SHALL marcar el primer Paso_Reto como en curso y los restantes como pendientes.
3. WHEN un Detector_Reto indica que la condición del Paso_Reto en curso se cumple, THE Motor_Retos SHALL marcar ese paso como completado y pasar el siguiente paso a en curso.
4. WHEN el último Paso_Reto pasa a completado, THE Motor_Retos SHALL marcar el Reto_Guiado como completado.
5. WHILE un Paso_Reto está en curso, THE Motor_Retos SHALL calcular un progreso numérico entre 0.0 y 1.0 a partir de las observaciones recibidas.
6. WHEN el tiempo transcurrido de un Paso_Reto en curso supera su tiempo máximo, THE Motor_Retos SHALL marcar el paso como agotado y ofrecer reintentar el paso.
7. WHEN el usuario solicita omitir un Paso_Reto, THE Motor_Retos SHALL marcar el paso como omitido sin contarlo como completado.
8. WHEN el usuario solicita reiniciar el Reto_Guiado, THE Motor_Retos SHALL volver todos los pasos a pendiente salvo el primero, que pasa a en curso.
9. THE Motor_Retos SHALL calcular el Estado_Reto únicamente a partir de las observaciones y de las marcas de tiempo de las muestras, sin leer el reloj real.
10. FOR ALL secuencias de observaciones, THE Motor_Retos SHALL producir el mismo Estado_Reto al procesar la secuencia dos veces desde el estado inicial (determinismo).
11. IF una Observacion contiene un valor no finito, THEN THE Motor_Retos SHALL descartar la observación y conservar el Estado_Reto anterior.

### Requirement 2: Detectores de reto del acelerómetro

**User Story:** Como espectador de la demo, quiero que el reto del acelerómetro se complete cuando coloco el teléfono plano y luego lo inclino, para entender cómo se interpreta la gravedad.

#### Acceptance Criteria

1. WHEN el valor absoluto de Z es de al menos 9.3 m/s² y los valores absolutos de X e Y son como máximo 0.8 m/s² durante 1 s consecutivo de marcas de tiempo, THE Detector_Reto SHALL completar el paso "colocar el teléfono plano".
2. WHEN el ángulo de inclinación respecto de la posición plana es de al menos 30° durante 0.5 s consecutivos tras completar el paso plano, THE Detector_Reto SHALL completar el paso "inclinar el teléfono".
3. THE Funcion_Pura_Dominio de inclinación SHALL calcular el ángulo de inclinación como `acos(|z| / magnitud)` en grados dentro del rango [0, 90].
4. IF la magnitud del vector (X, Y, Z) es menor que 0.5 m/s², THEN THE Funcion_Pura_Dominio de inclinación SHALL devolver un ángulo de 0° y marcar la observación como no fiable.
5. WHERE el reto de sacudida está habilitado, THE Detector_Reto SHALL detectar una sacudida cuando la magnitud menos la gravedad supere 12 m/s² al menos 3 veces en una ventana de 1.5 s.
6. WHEN un paso del acelerómetro se completa, THE Demo_Interactiva SHALL mostrar el paso como completado y anunciarlo mediante una región semántica en vivo.

### Requirement 3: Detectores de reto del GPS

**User Story:** Como espectador de la demo, quiero caminar unos metros y ver cómo se acumula la distancia, para entender el filtro de distancia y la precisión del GPS.

#### Acceptance Criteria

1. THE Funcion_Pura_Dominio de distancia SHALL calcular la distancia entre dos coordenadas con la fórmula de haversine, en metros.
2. THE Funcion_Pura_Dominio de distancia SHALL devolver 0 m cuando ambas coordenadas son iguales y el mismo valor al intercambiar origen y destino (simetría).
3. WHEN una posición llega con precisión horizontal de 30 m o menos, THE Detector_Reto SHALL sumar la distancia respecto de la última posición válida al total acumulado.
4. IF una posición llega con precisión horizontal mayor que 30 m, THEN THE Detector_Reto SHALL descartar la posición sin modificar el total acumulado.
5. WHEN la distancia acumulada alcanza 20 m, THE Detector_Reto SHALL completar el paso "caminar 20 metros".
6. WHILE el paso de caminar está en curso, THE Demo_Interactiva SHALL mostrar los metros acumulados con un decimal y el progreso hacia 20 m.
7. THE Demo_Interactiva SHALL iniciar la suscripción de seguimiento con un filtro de distancia de 5 m y permitir ver ese valor en el Panel_Explicativo.
8. THE Detector_Reto SHALL calcular la distancia acumulada sin exponer ni almacenar coordenadas absolutas fuera de la memoria del proceso.

### Requirement 4: Detectores de reto del sensor de luz

**User Story:** Como espectador de la demo, quiero tapar el sensor y ver cómo cambia la categoría de luz, para entender los lux y sus rangos.

#### Acceptance Criteria

1. THE Funcion_Pura_Dominio de luz SHALL clasificar una iluminancia en "oscuro" cuando es menor que 10 lx, en "interior" cuando está entre 10 lx incluido y 1000 lx excluido, y en "luz intensa o sol" cuando es de 1000 lx o más.
2. IF la iluminancia es negativa o no finita, THEN THE Funcion_Pura_Dominio de luz SHALL devolver un resultado de lectura inválida en lugar de una categoría.
3. FOR ALL pares de iluminancias válidas a y b con a menor o igual que b, THE Funcion_Pura_Dominio de luz SHALL devolver una categoría de rango menor o igual para a que para b (monotonía).
4. WHEN la categoría baja a "oscuro" y el valor cae al menos un 80 % respecto de la lectura base del paso, THE Detector_Reto SHALL completar el paso "tapar el sensor".
5. WHEN el valor vuelve a una categoría distinta de "oscuro" tras completar el paso de tapar, THE Detector_Reto SHALL completar el paso "destapar el sensor".
6. WHEN la categoría cambia, THE Demo_Interactiva SHALL anunciar la nueva categoría mediante una región semántica en vivo.

### Requirement 5: Panel explicativo "¿Qué estoy viendo?"

**User Story:** Como persona sin conocimientos de sensores, quiero que la app me traduzca el valor a lenguaje claro, para saber qué significa lo que veo.

#### Acceptance Criteria

1. WHILE una Demo_Interactiva recibe muestras, THE Panel_Explicativo SHALL mostrar una frase en español que interprete el valor actual (por ejemplo, "9.8 m/s² en Z: el teléfono está plano").
2. THE Panel_Explicativo SHALL mostrar la unidad del valor y el rango normal esperado para ese hardware.
3. THE Funcion_Pura_Dominio de interpretación SHALL devolver una clave de interpretación (enumeración) y los valores numéricos asociados, y THE Catalogo_Textos SHALL traducir esa clave a texto en español.
4. WHEN la clave de interpretación cambia, THE Panel_Explicativo SHALL actualizar la frase y anunciar el cambio mediante una región semántica en vivo, como máximo una vez por segundo.
5. IF aún no hay ninguna muestra, THEN THE Panel_Explicativo SHALL mostrar el texto de espera "Esperando datos del sensor" en lugar de una interpretación.
6. IF el valor está fuera del rango normal del hardware, THEN THE Panel_Explicativo SHALL indicar que el valor es inusual y mostrar la causa posible del Catalogo_Textos.
7. THE Panel_Explicativo SHALL mostrar todo texto con un tamaño de fuente de al menos kMinFontSize.

### Requirement 6: Bloque "Cómo lo hace el código" y teoría enlazada

**User Story:** Como desarrollador asistente a la presentación, quiero ver el fragmento real que produce el dato y llegar a la teoría, para relacionar la demo con el código.

#### Acceptance Criteria

1. THE Bloque_Codigo SHALL mostrar un fragmento de código real de `lib/` que obtiene o procesa el dato de la demo, con el nombre del archivo de origen.
2. THE Bloque_Codigo SHALL mostrar el fragmento con fuente monoespaciada, desplazamiento horizontal cuando la línea no cabe y selección de texto habilitada.
3. WHEN el usuario activa el enlace a la teoría del Bloque_Codigo, THE Showcase_App SHALL abrir la Seccion_Teorica en el tema correspondiente a la demo.
4. THE Bloque_Codigo SHALL ofrecer una etiqueta semántica que describa en español qué hace el fragmento, sin leer símbolos de código línea por línea.
5. FOR ALL fragmentos del Catalogo_Textos, THE suite de pruebas SHALL verificar que el fragmento, normalizados los espacios en blanco, aparece en el archivo de origen indicado.
6. IF el archivo de origen deja de contener el fragmento, THEN THE suite de pruebas SHALL fallar indicando el identificador del fragmento.
7. WHERE un componente no tiene tema propio en la Seccion_Teorica, THE Showcase_App SHALL incluir un tema teórico nuevo para ese hardware con resumen, fragmento y demo relacionada.

### Requirement 7: Explicación clara de fallos de permiso y de sensor

**User Story:** Como usuario, quiero entender por qué falló un permiso o un sensor y qué puedo hacer, para resolverlo sin conocimientos técnicos.

#### Acceptance Criteria

1. WHEN una Demo_Interactiva recibe un HardwareFailure, THE Explicador_Fallos SHALL mostrar la causa probable y al menos una acción sugerida en español, sin mostrar el mensaje técnico original como único contenido.
2. THE Explicador_Fallos SHALL cubrir cada subtipo de HardwareFailure con una causa y una acción distintas: PermissionFailure, UnsupportedFailure, TimeoutFailure, CancelledFailure, LockedOutFailure, NotEnrolledFailure, DeviceBusyFailure, IoFailure y UnknownFailure.
3. FOR ALL valores de HardwareFailure, THE Explicador_Fallos SHALL devolver una explicación no vacía (totalidad).
4. WHEN el fallo es PermissionFailure, THE Explicador_Fallos SHALL ofrecer la acción de reintentar y la acción de abrir los ajustes del sistema.
5. WHEN el fallo es UnsupportedFailure, THE Explicador_Fallos SHALL indicar que el dispositivo o la plataforma no incluye ese hardware y no ofrecer reintento.
6. THE Explicador_Fallos SHALL conservar el botón de reintento existente con Objetivo_Tactil de al menos 48 dp.
7. WHEN el Explicador_Fallos muestra un fallo nuevo, THE Demo_Interactiva SHALL anunciarlo mediante una región semántica en vivo.
8. THE Explicador_Fallos SHALL excluir de la explicación visible y de los registros cualquier Dato_Sensible presente en el mensaje del fallo.

### Requirement 8: Gráfica viva de los últimos 10 segundos

**User Story:** Como espectador, quiero ver una gráfica por eje de los últimos 10 s, para observar cómo evoluciona el sensor.

#### Acceptance Criteria

1. THE Grafica_Viva SHALL dibujarse con `CustomPaint` sin usar paquetes de gráficos externos.
2. THE Ventana_Muestras SHALL retener solo las muestras cuya marca de tiempo esté dentro de los 10 s anteriores a la muestra más reciente y un máximo de 600 muestras por serie.
3. FOR ALL secuencias de muestras con marcas de tiempo no decrecientes, THE Ventana_Muestras SHALL cumplir que la diferencia entre la última y la primera marca retenida es menor o igual que 10 s (invariante).
4. FOR ALL secuencias de muestras, THE Ventana_Muestras SHALL conservar el orden de llegada de las muestras retenidas.
5. IF una muestra llega con marca de tiempo anterior a la última retenida, THEN THE Ventana_Muestras SHALL descartar esa muestra.
6. THE Grafica_Viva SHALL usar un Limitador_Repintado de como máximo 15 redibujados por segundo.
7. WHILE la suscripción está pausada por el ciclo de vida, THE Grafica_Viva SHALL dejar de redibujarse y conservar las muestras retenidas hasta la reanudación.
8. WHEN el usuario cambia la frecuencia de muestreo, THE Grafica_Viva SHALL conservar la ventana y seguir añadiendo muestras sin reiniciar el dibujo.
9. THE Grafica_Viva SHALL escalar el eje vertical al rango configurado de la demo y recortar los valores fuera de rango al borde del gráfico.
10. THE Grafica_Viva SHALL distinguir cada eje por color y por patrón de trazo, y mostrar la leyenda con texto de al menos kMinFontSize.
11. THE Grafica_Viva SHALL ofrecer una etiqueta semántica con el último valor de cada eje, actualizada como máximo una vez por segundo, en lugar de describir cada punto.
12. WHEN la demo se elimina, THE Ventana_Muestras SHALL liberar todas sus muestras.

### Requirement 9: Visualizaciones vivas específicas por hardware

**User Story:** Como espectador, quiero visualizaciones propias de cada sensor, para entender el dato de forma intuitiva.

#### Acceptance Criteria

1. WHILE el acelerómetro entrega muestras, THE Nivel_Burbuja SHALL desplazar la burbuja de forma proporcional a X e Y, limitada al borde del círculo, y mostrar el ángulo de inclinación en grados.
2. WHILE el magnetómetro entrega muestras, THE Brujula SHALL girar la aguja según el rumbo calculado y mostrar el rumbo en grados enteros de 0 a 359 con el punto cardinal.
3. WHILE el giroscopio entrega muestras, THE Rotacion_Telefono SHALL mostrar la rotación acumulada del teléfono alrededor del eje Z en grados normalizados al rango [0, 360).
4. WHILE el audio o el sensor de luz entregan valores, THE Medidor_Nivel SHALL mostrar una barra proporcional al valor dentro de su rango, con la categoría y el valor numérico en texto.
5. WHILE el seguimiento de GPS está activo y el usuario ha activado el rastro, THE Rastro_GPS SHALL dibujar la trayectoria relativa en metros respecto del primer punto válido, con una escala en metros visible.
6. THE Rastro_GPS SHALL permanecer desactivado por defecto y mostrar un aviso de privacidad antes de activarse.
7. THE Rastro_GPS SHALL retener como máximo 200 puntos y descartar los más antiguos al superar ese límite.
8. THE Rastro_GPS SHALL omitir mapas, teselas y cualquier solicitud de red a terceros.
9. THE Visualizacion_Viva SHALL usar un Limitador_Repintado de como máximo 15 redibujados por segundo.
10. THE Visualizacion_Viva SHALL ofrecer una etiqueta semántica con el valor actual en texto, actualizada como máximo una vez por segundo.
11. WHERE el Tema_Alto_Contraste está activo, THE Visualizacion_Viva SHALL usar colores con relación de contraste de al menos 3.0:1 contra el fondo para los elementos gráficos y de al menos 7.0:1 para el texto.
12. THE Visualizacion_Viva SHALL transmitir cada estado también mediante texto o forma, sin depender solo del color.
13. IF no hay muestras o el sensor está inactivo, THEN THE Visualizacion_Viva SHALL mostrar un estado vacío con el texto "Sin datos" en lugar de un valor inventado.

### Requirement 10: Funciones puras de conversión y cálculo

**User Story:** Como mantenedor, quiero que las conversiones sean funciones puras de dominio, para probarlas con propiedades y reutilizarlas en todas las demos.

#### Acceptance Criteria

1. THE Funcion_Pura_Dominio de altura SHALL convertir una presión en hPa y una presión de referencia en hPa a metros con la fórmula barométrica internacional.
2. FOR ALL presiones de referencia válidas, THE Funcion_Pura_Dominio de altura SHALL devolver 0 m cuando la presión es igual a la referencia.
3. FOR ALL pares de presiones p1 y p2 con p1 menor o igual que p2 y referencia fija, THE Funcion_Pura_Dominio de altura SHALL devolver una altura para p1 mayor o igual que para p2 (monotonía decreciente).
4. IF la presión o la referencia es no finita o menor o igual que 0, THEN THE Funcion_Pura_Dominio de altura SHALL devolver un resultado de lectura inválida.
5. THE Funcion_Pura_Dominio de integración angular SHALL acumular la velocidad angular en rad/s multiplicada por el intervalo entre marcas de tiempo y devolver grados.
6. IF el intervalo entre dos muestras es negativo o mayor que 1 s, THEN THE Funcion_Pura_Dominio de integración angular SHALL omitir ese intervalo sin modificar el ángulo acumulado.
7. FOR ALL secuencias de velocidad angular constante w durante un tiempo total T con intervalos válidos, THE Funcion_Pura_Dominio de integración angular SHALL devolver w por T en grados con una tolerancia de 1e-6 grados.
8. THE Funcion_Pura_Dominio de rumbo SHALL calcular el rumbo en grados enteros dentro del rango [0, 359] a partir de las componentes X e Y del campo magnético.
9. THE Funcion_Pura_Dominio de rumbo SHALL asignar un punto cardinal de ocho direcciones a cada rumbo, con ventanas de 45° centradas en cada punto.
10. IF la magnitud del campo magnético es menor que 25 µT o mayor que 65 µT, THEN THE Funcion_Pura_Dominio de interferencia SHALL señalar posible interferencia magnética.
11. THE Funcion_Pura_Dominio de normalización de ángulos SHALL devolver siempre un valor en [0, 360) y cumplir que normalizar dos veces produce el mismo resultado (idempotencia).
12. THE Funcion_Pura_Dominio de categorización de audio SHALL clasificar un nivel en dB en las categorías "silencio", "conversación" y "ruidoso" con umbrales constantes definidos en el dominio.
13. FOR ALL entradas finitas, THE Funcion_Pura_Dominio de conversión SHALL devolver el mismo resultado en llamadas repetidas (determinismo).
14. THE Funcion_Pura_Dominio SHALL excluir cualquier importación de Flutter, de plugins, de `data` y de `presentation`.

### Requirement 11: Retos de giroscopio, magnetómetro, barómetro, proximidad y háptica (fase 2)

**User Story:** Como espectador, quiero retos guiados en el resto de sensores y en la háptica, para probar cada hardware con una acción concreta.

#### Acceptance Criteria

1. WHEN el ángulo acumulado del giroscopio alcanza 90° con una tolerancia de ±10° dentro de los 10 s del paso, THE Detector_Reto SHALL completar el paso "girar el teléfono 90°".
2. WHEN el rumbo permanece dentro de ±10° del norte durante 2 s sin interferencia magnética, THE Detector_Reto SHALL completar el paso "apuntar al norte".
3. WHILE se detecta posible interferencia magnética, THE Demo_Interactiva SHALL mostrar un aviso de interferencia en texto y pausar el avance del paso "apuntar al norte".
4. WHEN la altura relativa suavizada con Filtro_Paso_Bajo sube al menos 2.5 m respecto de la referencia, THE Detector_Reto SHALL completar el paso "subir un piso".
5. WHEN el sensor de proximidad pasa de lejos a cerca y luego de cerca a lejos, THE Detector_Reto SHALL completar los pasos "acercar la mano" y "alejar la mano" en ese orden.
6. WHEN el `HapticsService` ejecuta con éxito las intensidades ligera, media y fuerte y el usuario indica cuál sintió más fuerte, THE Detector_Reto SHALL completar el reto "comparar intensidades".
7. IF `hasVibrator` devuelve falso, THEN THE Demo_Interactiva SHALL indicar en lenguaje claro que el dispositivo no tiene motor de vibración y deshabilitar los pasos de háptica.
8. WHEN el paso de altura se completa, THE Demo_Interactiva SHALL mostrar la diferencia de presión en hPa y la altura estimada en metros.

### Requirement 12: Retos de audio, batería, cámara y biometría (fase 2)

**User Story:** Como espectador, quiero retos guiados también en audio, batería, cámara y biometría, para ver los resultados reales de esos servicios.

#### Acceptance Criteria

1. WHEN el nivel de audio permanece en la categoría "silencio" durante 2 s y luego alcanza la categoría "conversación", THE Detector_Reto SHALL completar los pasos "hacer silencio" y "hablar" en ese orden.
2. WHEN el `BatteryService` informa un cambio de `BatteryChargeState` entre cargando y descargando, THE Detector_Reto SHALL completar el paso "conectar o desconectar el cargador".
3. WHEN el `CameraService` completa una captura con éxito, THE Detector_Reto SHALL completar el paso "tomar una foto".
4. WHEN el `BiometricService` resuelve una autenticación, THE Demo_Interactiva SHALL mostrar el resultado y la explicación del Explicador_Fallos cuando el resultado es un fallo.
5. THE Demo_Interactiva de audio, cámara y biometría SHALL conservar la solicitud de permiso con diálogo de justificación del spec base antes de iniciar un reto.
6. THE Demo_Interactiva de cámara y audio SHALL excluir del reto cualquier almacenamiento o visualización persistente del contenido capturado.

### Requirement 13: Plantilla de demo interactiva y reutilización

**User Story:** Como desarrollador, quiero una plantilla que organice las secciones de una demo interactiva, para replicar el patrón en cada hardware sin duplicar código.

#### Acceptance Criteria

1. THE Plantilla_Demo SHALL organizar las secciones en este orden: estado de suscripción, Visualizacion_Viva, Panel_Explicativo, Reto_Guiado, selector de frecuencia, Bloque_Codigo y Tarjeta_Curiosidades cuando exista.
2. THE Plantilla_Demo SHALL alojar su contenido dentro de `DemoScaffold` y conservar el acceso a la teoría, la tecla Escape y la integración con el LifecycleCoordinator.
3. THE Plantilla_Demo SHALL aceptar cada sección como parámetro opcional y omitir las secciones no proporcionadas.
4. THE Plantilla_Demo SHALL ofrecer un desplazamiento vertical único y adaptarse a anchuras compactas sin desbordamiento hasta 320 dp con factor de escala de texto 2.0.
5. THE Plantilla_Demo SHALL mantener un orden de foco lógico con indicador de foco visible en cada control.
6. THE Showcase_App SHALL migrar a la Plantilla_Demo las demos piloto de acelerómetro, GPS y luz en la fase 1 y las demás demos de sensores, háptica, audio, batería, cámara y biometría en la fase 2.
7. WHEN una demo migrada se abre, THE Demo_Interactiva SHALL conservar sin cambios el dato crudo, el selector de frecuencia, el indicador de suscripción y el banner de error con reintento que ya existían.
8. THE Showcase_App SHALL reutilizar el `SensorStreamBloc` y el `UiRateLimiter` existentes en lugar de crear BLoCs de sensor paralelos.

### Requirement 14: Ciclo de vida, rendimiento y recursos

**User Story:** Como usuario, quiero que la app no consuma batería ni memoria cuando no la uso, para que las demos sean seguras de dejar abiertas.

#### Acceptance Criteria

1. WHEN la aplicación pasa a segundo plano, THE Demo_Interactiva SHALL pausar la suscripción del sensor, la Grafica_Viva, las animaciones y los temporizadores del Motor_Retos mediante el LifecycleCoordinator.
2. WHEN la aplicación vuelve a primer plano, THE Demo_Interactiva SHALL reanudar solo las suscripciones que estaban activas antes de la pausa.
3. WHILE la suscripción está pausada, THE Motor_Retos SHALL detener el conteo del tiempo máximo del Paso_Reto en curso y reanudarlo al volver.
4. IF la reanudación falla, THEN THE Demo_Interactiva SHALL mostrar el motivo mediante el Explicador_Fallos y el indicador de suscripción inactiva del DemoScaffold.
5. WHEN la demo se elimina, THE Demo_Interactiva SHALL cancelar sus suscripciones, cerrar sus BLoCs y liberar la Ventana_Muestras y el Rastro_GPS.
6. THE Demo_Interactiva SHALL cumplir que ninguna Visualizacion_Viva se redibuje más de 15 veces por segundo con una entrada de 50 muestras por segundo.
7. THE Demo_Interactiva SHALL mantener la memoria de la Ventana_Muestras acotada por 600 muestras por serie sin importar el tiempo de ejecución.
8. THE Visualizacion_Viva SHALL encapsular su dibujo en un `RepaintBoundary` para aislar el redibujado del resto de la pantalla.

### Requirement 15: Accesibilidad de la experiencia interactiva

**User Story:** Como persona con discapacidad visual, motriz o cognitiva, quiero que los retos, gráficas y explicaciones sean accesibles, para usar las demos con apoyos tecnológicos.

#### Acceptance Criteria

1. THE Demo_Interactiva SHALL usar un tamaño de fuente de al menos kMinFontSize en todos los textos nuevos.
2. THE Demo_Interactiva SHALL ofrecer Objetivo_Tactil de al menos 48 dp en todos los controles nuevos (iniciar, reintentar, omitir, reiniciar, activar rastro).
3. WHEN un Paso_Reto cambia de estado, THE Demo_Interactiva SHALL anunciar el cambio mediante una región semántica en vivo con el nombre del paso y su nuevo estado.
4. THE Demo_Interactiva SHALL exponer el progreso del Paso_Reto como valor semántico en porcentaje entero.
5. WHERE el Tema_Alto_Contraste está activo, THE Demo_Interactiva SHALL cumplir una relación de contraste de texto de al menos 7.0:1 y de elementos gráficos de al menos 3.0:1.
6. WHERE el sistema indica reducir animaciones, THE Visualizacion_Viva SHALL actualizar el dibujo sin transiciones animadas adicionales.
7. THE Demo_Interactiva SHALL permitir completar todo el flujo (iniciar, omitir, reiniciar, reintentar, abrir teoría) solo con teclado, con indicador de foco visible.
8. THE Demo_Interactiva SHALL ofrecer un equivalente textual para toda información transmitida por un dibujo.
9. THE Catalogo_Textos SHALL redactar las instrucciones de cada Paso_Reto en frases de una sola acción, en español claro.

### Requirement 16: Textos centralizados en español

**User Story:** Como mantenedor, quiero todos los textos explicativos en un solo lugar, para revisarlos, corregirlos y probarlos fácilmente.

#### Acceptance Criteria

1. THE Catalogo_Textos SHALL contener todas las instrucciones de retos, interpretaciones, rangos normales, nombres de unidades, explicaciones de fallos, curiosidades y avisos nuevos, en español.
2. THE Funcion_Pura_Dominio SHALL devolver claves (enumeraciones) y valores numéricos, y THE Catalogo_Textos SHALL asociar cada clave con su texto.
3. FOR ALL claves de interpretación, instrucción de paso y fallo, THE Catalogo_Textos SHALL devolver un texto no vacío (cobertura total).
4. THE Catalogo_Textos SHALL mantener los nombres de tecnologías, paquetes y fragmentos de código en su forma original.
5. THE Demo_Interactiva SHALL excluir cadenas de texto en español definidas directamente en los widgets, salvo las ya existentes del spec base.

### Requirement 17: Privacidad y seguridad

**User Story:** Como usuario, quiero que mis coordenadas y datos sensibles no se muestren, registren ni envíen sin mi acción expresa, para proteger mi privacidad.

#### Acceptance Criteria

1. THE Demo_Interactiva de GPS SHALL ocultar las coordenadas absolutas por defecto y mostrar solo distancia, precisión y estado.
2. THE Demo_Interactiva SHALL excluir de los registros y de los mensajes de error cualquier coordenada, y THE SecureLogger SHALL enmascarar las que aparezcan.
3. THE Rastro_GPS SHALL almacenarse solo en memoria, sin persistencia en disco, sin envío por red y sin inclusión en registros.
4. WHEN el usuario activa el Rastro_GPS, THE Demo_Interactiva SHALL mostrar un aviso que indique que la trayectoria vive solo en la memoria de la sesión.
5. WHEN el usuario sale de la demo o solicita borrar el rastro, THE Demo_Interactiva SHALL eliminar todos los puntos del Rastro_GPS.
6. THE Showcase_App SHALL mantener el mecanismo existente de "Borrar datos de la demo" y registrar en él el borrado del Rastro_GPS cuando exista.
7. THE Showcase_App SHALL excluir de `pubspec.yaml` cualquier dependencia de analítica, publicidad, mapas o servicios de teselas.
8. THE Visualizacion_Viva SHALL omitir cualquier solicitud de red.

### Requirement 18: Dependencias, arquitectura y pruebas

**User Story:** Como mantenedor, quiero que la funcionalidad respete la arquitectura y esté cubierta por pruebas, para evitar regresiones.

#### Acceptance Criteria

1. THE Showcase_App SHALL añadir la lógica de detección y conversión en `lib/domain` y los widgets en `lib/presentation/learning`.
2. THE Showcase_App SHALL cumplir las reglas de importación existentes: dominio sin Flutter ni plugins, y presentación sin `data` ni plugins.
3. THE Showcase_App SHALL añadir cero dependencias nuevas a `pubspec.yaml` en `dependencies`.
4. IF una fase requiere una dependencia nueva, THEN THE equipo SHALL registrar la justificación en el diseño antes de añadirla.
5. THE suite de pruebas SHALL incluir una prueba de propiedades con `glados` para cada Funcion_Pura_Dominio de los requisitos 1, 2, 3, 4, 8, 10 y 11.
6. THE suite de pruebas SHALL incluir pruebas de BLoC con `bloc_test` y `mocktail` para el cubit de retos y el cubit de series, y las pruebas de widgets de cada sección de la Plantilla_Demo.
7. THE suite de pruebas SHALL reutilizar los mocks de `test/support/mocks/` y excluir mocks de `lib/`.
8. THE suite de pruebas SHALL incluir una prueba de accesibilidad por Demo_Interactiva que verifique tamaño de fuente mínimo, Objetivo_Tactil y etiquetas semánticas.

### Requirement 19: Mini-aplicaciones por hardware (fase 3, opcional)

**User Story:** Como espectador, quiero pequeñas utilidades prácticas por hardware, para ver para qué sirve cada sensor en una app real.

#### Acceptance Criteria

1. WHERE la fase 3 está habilitada, THE Mini_Aplicacion de acelerómetro SHALL contar sacudidas y estimar pasos con el detector de picos y un intervalo mínimo de 250 ms entre eventos.
2. WHERE la fase 3 está habilitada, THE Mini_Aplicacion de nivel SHALL mostrar el Nivel_Burbuja con la inclinación en grados y un indicador textual "nivelado" cuando la inclinación es menor que 1°.
3. WHERE la fase 3 está habilitada, THE Mini_Aplicacion de altímetro relativo SHALL mostrar la altura relativa en metros con un botón "Fijar referencia" que reinicia el cero.
4. WHERE la fase 3 está habilitada, THE Mini_Aplicacion de luz SHALL sugerir el modo oscuro cuando la categoría es "oscuro" durante al menos 3 s y el modo claro cuando es "luz intensa o sol" durante al menos 3 s.
5. WHERE la fase 3 está habilitada, THE Mini_Aplicacion de audio SHALL mostrar los decibelios actuales con su categoría ("silencio", "conversación", "ruidoso") en el Medidor_Nivel.
6. WHERE la fase 3 está habilitada, THE Mini_Aplicacion de brújula SHALL mostrar la Brujula con el rumbo, el punto cardinal y el aviso de interferencia.
7. THE Mini_Aplicacion SHALL reutilizar las Funciones_Puras_Dominio de los requisitos 2, 4 y 10 y excluir duplicados de la lógica.
8. THE Mini_Aplicacion SHALL cumplir los requisitos 14, 15, 16 y 17 igual que una Demo_Interactiva.
9. IF el usuario rechaza la sugerencia de modo oscuro, THEN THE Mini_Aplicacion de luz SHALL conservar el tema actual y no repetir la sugerencia durante 60 s.

### Requirement 20: Laboratorio multisensor (fase 3)

**User Story:** Como espectador, quiero combinar varios sensores y comparar datos crudos con filtrados, para entender la fusión de sensores y sus límites.

#### Acceptance Criteria

1. WHERE la fase 3 está habilitada, THE Laboratorio_Multisensor SHALL calcular la orientación (cabeceo, alabeo y rumbo) con un Filtro_Complementario que combina acelerómetro, giroscopio y magnetómetro.
2. THE Funcion_Pura_Dominio del Filtro_Complementario SHALL devolver cabeceo y alabeo en [-180, 180] y rumbo en [0, 360).
3. FOR ALL entradas con giroscopio en cero y acelerómetro constante, THE Funcion_Pura_Dominio del Filtro_Complementario SHALL converger al ángulo calculado solo con el acelerómetro (convergencia).
4. WHERE la fase 3 está habilitada, THE Laboratorio_Multisensor SHALL mostrar en una misma Grafica_Viva la serie cruda y la serie filtrada con el Filtro_Paso_Bajo y un control de `alfa` entre 0.05 y 1.0.
5. THE Funcion_Pura_Dominio del Filtro_Paso_Bajo SHALL devolver con `alfa` igual a 1.0 la misma serie de entrada (identidad).
6. FOR ALL series de entrada, THE Funcion_Pura_Dominio del Filtro_Paso_Bajo SHALL devolver una serie cuyos valores permanecen entre el mínimo y el máximo de la entrada (acotación).
7. WHERE la fase 3 está habilitada, THE Showcase_App SHALL ofrecer el selector de frecuencia de muestreo de `SamplingRate` en todos los sensores con suscripción, incluido el magnetómetro, el barómetro y el giroscopio, conservando el comportamiento `restartable` de cambio de frecuencia.
8. IF un sensor del laboratorio no está disponible, THEN THE Laboratorio_Multisensor SHALL mostrar el Explicador_Fallos para ese sensor y continuar con los sensores disponibles, con la orientación marcada como parcial.
9. THE Tarjeta_Curiosidades SHALL mostrar para cada hardware su precisión típica, sus límites de rango y una curiosidad en español, tomados del Catalogo_Textos.
10. WHILE la app está en segundo plano, THE Laboratorio_Multisensor SHALL pausar todas sus suscripciones mediante el LifecycleCoordinator y reanudar solo las que estaban activas.
