# Requirements Document

## Introduction

Native Hardware Showcase App es una aplicación Flutter (Android, iOS, Web y Desktop) que sirve como demostración en vivo para la presentación "Manejo de Componentes de Hardware Nativo con Flutter". La app expone un menú principal con una tarjeta por componente de hardware (cámara, biometría, GPS, sensores de movimiento, conectividad, audio, háptica, pantalla, sistema y periféricos). Cada tarjeta indica la disponibilidad en la plataforma actual, el estado del permiso y abre una demo en vivo. Además, incluye una sección teórica que se corresponde con las diapositivas (Platform Channels, FFI, Plugins Federados, Platform Views, estrategias multiplataforma, flujo de permisos, buenas prácticas y privacidad).

Las demos prioritarias son Biometría, Acelerómetro y GPS con fallback multiplataforma. La app sigue Clean Architecture por capas, con servicios de hardware detrás de interfaces abstractas, inyección de dependencias, un gestor de estado (Bloc) y mocks de hardware para pruebas y para entornos sin hardware.

## Glossary

- **Showcase_App**: La aplicación Flutter completa descrita en este documento.
- **Menu_Principal**: Pantalla inicial que lista las tarjetas de componentes de hardware.
- **Tarjeta_Hardware**: Elemento del Menu_Principal que representa un componente de hardware y muestra su disponibilidad, el estado del permiso y un acceso a la demo.
- **Demo**: Pantalla interactiva que ejercita un componente de hardware concreto.
- **Servicio_Hardware**: Interfaz abstracta de la capa de dominio que encapsula el acceso a un componente de hardware.
- **Implementacion_Real**: Implementación de un Servicio_Hardware que usa el plugin o canal nativo correspondiente.
- **Implementacion_Mock**: Implementación de un Servicio_Hardware que entrega datos simulados sin acceder al hardware.
- **Selector_Plataforma**: Componente que determina la plataforma actual mediante kIsWeb y defaultTargetPlatform.
- **Estado_Disponibilidad**: Valor que indica si un componente es disponible, simulado (mock) o no soportado en la plataforma actual.
- **Gestor_Permisos**: Componente que encapsula permission_handler y el flujo de permisos.
- **Estado_Permiso**: Uno de: concedido, denegado, denegado permanentemente, restringido, limitado, no requerido.
- **Dialogo_Justificacion**: Diálogo que explica el motivo de un permiso antes de solicitarlo al sistema.
- **Servicio_Biometria**: Servicio_Hardware que usa local_auth y devuelve un resultado booleano de autenticación.
- **Servicio_Acelerometro**: Servicio_Hardware que expone el stream del acelerómetro mediante sensors_plus.
- **Indicador_Acelerometro**: Widget gráfico que se desplaza según los valores del acelerómetro.
- **Servicio_GPS**: Servicio_Hardware que expone la posición mediante geolocator.
- **Fallback_Ubicacion_IP**: Mecanismo que obtiene una ubicación aproximada por dirección IP cuando no hay GPS.
- **Canal_Dispositivo**: MethodChannel propio que devuelve información del dispositivo, implementado en Kotlin y Swift.
- **Canal_Eventos**: EventChannel propio que emite un stream desde código nativo Kotlin y Swift.
- **Modulo_FFI**: Código C/C++ invocado desde Dart mediante dart:ffi.
- **Vista_Nativa**: Vista incrustada mediante AndroidView o UiKitView.
- **Seccion_Teorica**: Sección informativa que mapea cada tema de las diapositivas a una pantalla de la app.
- **Registro_Seguro**: Mecanismo de logging que filtra datos sensibles.
- **Datos_Sensibles**: Coordenadas precisas, datos biométricos, SSID, direcciones IP, contenido NFC, audio grabado e identificadores de dispositivo.
- **Frecuencia_Muestreo**: Intervalo entre muestras de un sensor, configurado mediante SensorInterval.

## Requirements

### Requisito 1: Menú principal con tarjetas de hardware

**User Story:** Como presentador, quiero un menú con una tarjeta por componente de hardware, para navegar rápidamente a cada demo durante la presentación.

#### Criterios de Aceptación

1. WHEN el usuario abre el Menu_Principal, THE Menu_Principal SHALL mostrar exactamente 21 Tarjeta_Hardware, una por cada componente: cámara, biometría, GPS, acelerómetro, giroscopio, magnetómetro, barómetro, conectividad, BLE, NFC, audio, háptica, sensor de luz, proximidad, multi-touch, batería, almacenamiento, periféricos de entrada, Platform Channels, FFI y Platform Views.
2. THE Tarjeta_Hardware SHALL mostrar el nombre del componente, el Estado_Disponibilidad (disponible, simulado o no soportado) y el Estado_Permiso (concedido, denegado, denegado permanentemente, restringido, limitado o no requerido) como texto visible.
3. WHEN el usuario toca una Tarjeta_Hardware cuyo Estado_Disponibilidad es disponible o simulado, THE Showcase_App SHALL abrir la Demo correspondiente en un plazo de 1 segundo.
4. WHEN el usuario toca una Tarjeta_Hardware cuyo Estado_Disponibilidad es no soportado, THE Showcase_App SHALL mostrar un mensaje que indique el motivo de la falta de soporte en la plataforma actual, mantener al usuario en el Menu_Principal y no abrir ninguna Demo.
5. THE Menu_Principal SHALL mostrar las Tarjeta_Hardware de Biometría, Acelerómetro y GPS en las tres primeras posiciones, antes de las demás tarjetas.
6. THE Menu_Principal SHALL ofrecer un control visible que, al activarse, abra la Seccion_Teorica.
7. WHEN el Estado_Permiso de un componente cambia, THE Menu_Principal SHALL actualizar el Estado_Permiso mostrado en la Tarjeta_Hardware correspondiente en un plazo de 1 segundo.
8. WHILE el ancho de pantalla es menor que 600 dp, THE Menu_Principal SHALL usar la distribución compacta, y WHILE el ancho de pantalla es de 600 dp o más, THE Menu_Principal SHALL usar la distribución amplia.
9. IF el cálculo del Estado_Disponibilidad o del Estado_Permiso de una Tarjeta_Hardware falla, THEN THE Menu_Principal SHALL mostrar esa tarjeta con Estado_Disponibilidad no soportado e indicar el error en la tarjeta, sin ocultar las demás tarjetas ni cerrar la Showcase_App.

### Requisito 2: Detección de plataforma y disponibilidad

**User Story:** Como presentador, quiero que la app detecte qué hardware existe en cada plataforma, para mostrar con claridad qué funciona y qué se simula.

#### Criterios de Aceptación

1. THE Selector_Plataforma SHALL determinar la plataforma actual usando kIsWeb y defaultTargetPlatform, y SHALL devolver exactamente uno de los valores: Android, iOS, Web, macOS, Windows o Linux.
2. THE Showcase_App SHALL mantener una matriz de soporte que asigna a cada uno de los 21 componentes listados en el Requisito 1 un Estado_Disponibilidad (disponible, simulado o no soportado) por cada plataforma (Android, iOS, Web, macOS, Windows, Linux).
3. WHEN la Showcase_App se inicia, THE Showcase_App SHALL calcular el Estado_Disponibilidad de cada componente a partir de la matriz de soporte y de la verificación de hardware en tiempo de ejecución, y SHALL completar el cálculo de todos los componentes en un plazo de 3 segundos.
4. IF la verificación de hardware en tiempo de ejecución de un componente no finaliza en 3 segundos o lanza una excepción, THEN THE Showcase_App SHALL asignar el Estado_Disponibilidad simulado cuando exista una Implementacion_Mock, o no soportado en caso contrario, y SHALL continuar calculando los demás componentes.
5. IF un componente no tiene hardware en la plataforma actual, THEN THE Showcase_App SHALL asignar el Estado_Disponibilidad simulado cuando exista una Implementacion_Mock, o no soportado en caso contrario.
6. THE Showcase_App SHALL seleccionar la implementación de cada Servicio_Hardware mediante importaciones condicionales de Dart, de modo que el código específico de dart:io o dart:html no se compile en plataformas incompatibles.
7. WHEN la Showcase_App se ejecuta en un emulador o simulador sin sensores, THE Showcase_App SHALL usar la Implementacion_Mock y mostrar la etiqueta "Simulado" en la Demo.
8. IF una llamada a un plugin lanza MissingPluginException, THEN THE Showcase_App SHALL capturar la excepción, asignar al componente el Estado_Disponibilidad no soportado, mostrar un mensaje que indique el componente afectado y el motivo, y mantenerse en ejecución sin cerrarse.
9. WHEN el Estado_Disponibilidad de un componente cambia durante la ejecución, THE Showcase_App SHALL reflejar el nuevo valor en la Tarjeta_Hardware correspondiente en un plazo de 1 segundo.

### Requisito 3: Demo de biometría

**User Story:** Como presentador, quiero autenticar con huella o Face ID, para demostrar que la biometría se delega al enclave seguro y devuelve solo un booleano.

#### Criterios de Aceptación

1. WHEN la Demo de biometría se abre, THE Servicio_Biometria SHALL consultar mediante local_auth si el dispositivo soporta biometría y qué tipos están inscritos, y THE Demo SHALL mostrar el resultado de la consulta en un plazo de 2 segundos.
2. WHEN el usuario pulsa el botón de autenticar, THE Servicio_Biometria SHALL solicitar la autenticación al sistema operativo con un mensaje de motivo de entre 1 y 100 caracteres.
3. WHEN la autenticación finaliza, THE Demo SHALL mostrar únicamente el resultado booleano de éxito o fallo, sin datos biométricos adicionales.
4. THE Servicio_Biometria SHALL exponer a las capas superiores únicamente un resultado booleano o un tipo de fallo tipado, sin datos biométricos en bruto.
5. IF el dispositivo no tiene biometría inscrita, THEN THE Demo SHALL mostrar un mensaje que indica que no hay biometría inscrita y SHALL ofrecer un botón para autenticar con el PIN, patrón o contraseña del dispositivo como alternativa.
6. IF el sistema bloquea la biometría por intentos fallidos, THEN THE Demo SHALL mostrar el tipo de bloqueo (temporal o permanente) y SHALL deshabilitar el botón de autenticar con biometría mientras dure el bloqueo.
7. IF el usuario cancela el diálogo de autenticación del sistema o la solicitud supera el tiempo de espera del sistema operativo, THEN THE Demo SHALL mostrar el resultado de fallo con un mensaje que indica cancelación o tiempo agotado, y SHALL mantener habilitado el botón de autenticar para reintentar.
8. IF el Servicio_Biometria lanza una excepción durante la consulta o la autenticación, THEN THE Demo SHALL mostrar un mensaje que indica el tipo de fallo de dominio, sin cerrarse, y SHALL permitir reintentar.
9. WHERE la plataforma no soporta local_auth (Web o Linux), THE Servicio_Biometria SHALL usar la Implementacion_Mock y THE Demo SHALL mostrar la etiqueta "Simulado" y dos botones que simulan éxito y fallo.
10. THE Demo SHALL mostrar un texto explicativo que indica que la comprobación biométrica ocurre en el enclave seguro del dispositivo.

### Requisito 4: Demo de acelerómetro

**User Story:** Como presentador, quiero ver un indicador gráfico que se mueve con el acelerómetro, para mostrar sensores en tiempo real mediante Streams.

#### Criterios de Aceptación

1. WHEN la Demo del acelerómetro se abre, THE Servicio_Acelerometro SHALL suscribirse al stream de sensors_plus con la Frecuencia_Muestreo por defecto (la más baja de las opciones disponibles) y SHALL mostrar la primera muestra en un plazo de 1 segundo desde la suscripción.
2. WHILE el stream del acelerómetro emite valores, THE Demo SHALL mostrar los valores numéricos de los ejes X, Y y Z en m/s² con exactamente dos decimales.
3. WHILE el stream del acelerómetro emite valores, THE Indicador_Acelerometro SHALL desplazar su posición de forma proporcional a los ejes X e Y, limitando el desplazamiento a los bordes del área del indicador cuando el valor del eje excede el rango representable.
4. THE Demo SHALL ofrecer exactamente tres opciones de Frecuencia_Muestreo mediante SensorInterval: juego (20 ms), UI (66 ms) y normal (200 ms).
5. WHEN el usuario cambia la Frecuencia_Muestreo, THE Servicio_Acelerometro SHALL cancelar la suscripción activa y crear una nueva con el intervalo seleccionado en un plazo de 500 ms, y THE Demo SHALL indicar la opción de Frecuencia_Muestreo activa.
6. WHERE la plataforma no dispone de acelerómetro (Web de escritorio, Windows, Linux o macOS), THE Servicio_Acelerometro SHALL usar la Implementacion_Mock que genera valores simulados, THE Demo SHALL mostrar la etiqueta "Simulado" y THE Demo SHALL permitir mover el Indicador_Acelerometro mediante arrastre con el puntero.
7. IF el stream del acelerómetro emite un error, THEN THE Demo SHALL conservar la última muestra mostrada, mostrar un mensaje de error que indique la causa, marcar la suscripción como inactiva y ofrecer un botón de reintento.
8. WHEN el usuario pulsa el botón de reintento, THE Servicio_Acelerometro SHALL crear una nueva suscripción con la Frecuencia_Muestreo seleccionada en un plazo de 500 ms y THE Demo SHALL ocultar el mensaje de error si la suscripción se establece.
9. IF la creación de la suscripción falla tras el reintento por falta de sensor (MissingPluginException o sensor no disponible), THEN THE Servicio_Acelerometro SHALL cambiar a la Implementacion_Mock y THE Demo SHALL mostrar la etiqueta "Simulado" sin cerrarse.

### Requisito 5: Demo de GPS con fallback multiplataforma

**User Story:** Como presentador, quiero mostrar la ubicación con distintos niveles de precisión y un fallback por IP, para explicar cómo se maneja la ausencia de GPS.

#### Criterios de Aceptación

1. WHEN la Demo de GPS se abre, THE Servicio_GPS SHALL comprobar si el servicio de ubicación está habilitado y el Estado_Permiso de ubicación, y THE Demo SHALL mostrar ambos valores en un plazo de 2 segundos.
2. WHEN el usuario pulsa obtener posición, THE Servicio_GPS SHALL devolver latitud (-90 a 90 grados), longitud (-180 a 180 grados), altitud (en metros), velocidad (en m/s) y precisión (en metros) usando la LocationAccuracy seleccionada, en un plazo máximo de 15 segundos.
3. IF el Servicio_GPS no obtiene una posición en 15 segundos, THEN THE Demo SHALL mostrar un mensaje de tiempo agotado, conservar la última posición mostrada y ofrecer un botón para reintentar.
4. THE Demo SHALL permitir seleccionar entre al menos tres valores de LocationAccuracy (baja, media y alta), con "media" como valor inicial.
5. WHEN el usuario activa el rastreo en tiempo real, THE Servicio_GPS SHALL emitir un stream de posiciones con un filtro de distancia configurable entre 0 y 1000 metros, con 10 metros como valor inicial.
6. WHEN el usuario desactiva el rastreo, THE Servicio_GPS SHALL cancelar la suscripción en un plazo de 500 ms.
7. IF el servicio de ubicación del dispositivo está deshabilitado, THEN THE Demo SHALL mostrar un aviso y un botón que abre los ajustes de ubicación.
8. IF el Estado_Permiso de ubicación es denegado o denegado permanentemente, THEN THE Demo SHALL aplicar el flujo de permisos definido en el Requisito 12 sin iniciar la obtención de posición.
9. IF el stream de posiciones emite un error durante el rastreo, THEN THE Demo SHALL detener el rastreo, mostrar un mensaje con la causa del error, conservar la última posición mostrada y ofrecer un botón para reintentar.
10. WHERE la plataforma es de escritorio o el GPS no está disponible, THE Servicio_GPS SHALL usar el Fallback_Ubicacion_IP tras la confirmación previa del usuario definida en el Requisito 14, y THE Demo SHALL indicar que la ubicación es aproximada y proviene de la IP.
11. IF el Fallback_Ubicacion_IP falla por falta de red o no responde en 10 segundos, THEN THE Servicio_GPS SHALL usar la Implementacion_Mock con coordenadas fijas y THE Demo SHALL mostrar la etiqueta "Simulado".
12. THE Demo SHALL mostrar un mapa o una representación textual de la posición, y SHALL ocultar las coordenadas por defecto hasta que el usuario las revele, para proteger los Datos_Sensibles durante la proyección.
13. WHEN el usuario cierra la Demo de GPS, THE Servicio_GPS SHALL cancelar cualquier suscripción de rastreo activa en un plazo de 500 ms.

### Requisito 6: Cámara

**User Story:** Como presentador, quiero capturar foto y video con la cámara, para demostrar captura visual con control de flash y zoom.

#### Criterios de Aceptación

1. WHEN la Demo de cámara se abre y el Estado_Permiso de cámara es concedido, THE Showcase_App SHALL mostrar la vista previa de la cámara trasera por defecto mediante el paquete camera en un plazo de 3 segundos.
2. WHERE el dispositivo dispone de cámara frontal y trasera, THE Demo SHALL permitir alternar entre ambas, y THE Showcase_App SHALL mostrar la vista previa de la cámara seleccionada en un plazo de 2 segundos tras la acción.
3. WHEN el usuario pulsa capturar foto, THE Showcase_App SHALL guardar la imagen en el directorio temporal de la aplicación y mostrar una miniatura en un plazo de 3 segundos.
4. WHEN el usuario inicia la grabación, THE Showcase_App SHALL mostrar un indicador de grabación activa y el tiempo transcurrido en segundos.
5. WHEN el usuario detiene la grabación, THE Showcase_App SHALL guardar el video en el directorio temporal de la aplicación y mostrar su ruta.
6. IF la grabación de video alcanza 60 segundos, THEN THE Showcase_App SHALL detener la grabación automáticamente, guardar el video en el directorio temporal y mostrar un aviso indicando que se alcanzó el límite de duración.
7. THE Demo SHALL ofrecer un control de flash o linterna con los modos apagado, automático y encendido, limitado a los modos que soporte la cámara activa.
8. THE Demo SHALL ofrecer un control de zoom restringido al rango comprendido entre el zoom mínimo y el zoom máximo que reporte la cámara activa.
9. WHERE el dispositivo no ofrece cámara con vista previa (Windows, Linux o Web sin permiso), THE Showcase_App SHALL ofrecer image_picker como alternativa para seleccionar un archivo, y THE Demo SHALL mostrar una miniatura del archivo seleccionado.
10. IF el usuario deniega el permiso de cámara, THEN THE Showcase_App SHALL aplicar el flujo de permisos definido en el Requisito 12 y no mostrar la vista previa.
11. IF la inicialización del CameraController falla o la captura de foto o video falla, THEN THE Showcase_App SHALL mostrar un mensaje de error que indique la causa mediante un tipo de fallo de dominio, conservar los archivos ya guardados y ofrecer un botón para reintentar sin cerrarse.
12. WHEN la Demo se cierra, THE Showcase_App SHALL detener cualquier grabación en curso y liberar el CameraController.

### Requisito 7: Sensores adicionales de movimiento y entorno

**User Story:** Como presentador, quiero mostrar giroscopio, magnetómetro, barómetro, luz y proximidad, para completar la categoría de sensores.

#### Criterios de Aceptación

1. WHEN el usuario abre la Demo del giroscopio, del magnetómetro o del barómetro, THE Showcase_App SHALL suscribirse al stream de sensors_plus correspondiente con la Frecuencia_Muestreo seleccionada mediante SensorInterval.
2. THE Demo del giroscopio, del magnetómetro y del barómetro SHALL ofrecer al menos tres opciones de Frecuencia_Muestreo y, WHEN el usuario cambia la opción, THE Showcase_App SHALL reiniciar la suscripción con el nuevo intervalo en un plazo de 500 ms.
3. WHILE el stream del giroscopio emite valores, THE Demo del giroscopio SHALL mostrar los valores de los ejes X, Y y Z en rad/s con dos decimales.
4. WHILE el stream del magnetómetro emite valores, THE Demo del magnetómetro SHALL mostrar una brújula con la orientación calculada a partir de los ejes X e Y, expresada en grados de 0 a 359, y los valores de los ejes X, Y y Z en µT con dos decimales.
5. WHILE el stream del barómetro emite valores, THE Demo del barómetro SHALL mostrar la presión en hPa con un decimal.
6. WHERE la plataforma es Android, THE Showcase_App SHALL ofrecer una Demo del sensor de luz, que muestre la iluminancia en lux, y una Demo del sensor de proximidad, que muestre el estado cerca o lejos, obtenidos mediante un canal nativo o plugin.
7. IF el sensor de luz o el de proximidad no existe en la plataforma actual, THEN THE Showcase_App SHALL usar la Implementacion_Mock con un control deslizante manual y mostrar la etiqueta "Simulado" en la Demo.
8. IF el giroscopio, el magnetómetro o el barómetro no existe en la plataforma actual y existe una Implementacion_Mock, THEN THE Showcase_App SHALL usar la Implementacion_Mock y mostrar la etiqueta "Simulado" en la Demo.
9. WHEN el usuario abre la Demo de multi-touch y gestos, THE Showcase_App SHALL mostrar el número de punteros activos, actualizado en un plazo de 100 ms tras cada cambio, y el último gesto detectado entre toque, doble toque, pellizco, rotación y arrastre.
10. WHEN el usuario retira todos los punteros de la Demo de multi-touch y gestos, THE Demo SHALL mostrar el número de punteros activos igual a 0 y conservar el último gesto detectado.
11. WHEN la Demo de refresco de pantalla se abre, THE Showcase_App SHALL mostrar la tasa de refresco en Hz, calculada a partir de los tiempos de fotograma de Flutter y actualizada al menos una vez por segundo.
12. IF un sensor emite un error o no está disponible, THEN THE Demo SHALL mostrar un mensaje que indica el motivo, ofrecer un botón para reintentar y mantener la Showcase_App en ejecución.

### Requisito 8: Conectividad (red, BLE, NFC)

**User Story:** Como presentador, quiero mostrar el estado de red, escaneo BLE y lectura NFC, para ejemplificar la conectividad inalámbrica.

#### Criterios de Aceptación

1. WHEN la Demo de red se abre, THE Demo de red SHALL mostrar el tipo de conexión actual (wifi, móvil, ethernet, bluetooth, VPN, ninguna u otra) mediante connectivity_plus y, cuando la plataforma lo permita, el SSID y la dirección IP mediante network_info_plus.
2. WHEN el tipo de conexión cambia, THE Demo de red SHALL actualizar el valor mostrado en un plazo de 2 segundos.
3. IF el SSID no está disponible por falta de permiso de ubicación o por restricciones de la plataforma, THEN THE Demo de red SHALL mostrar "No disponible" junto con un texto que indique la causa (permiso de ubicación no concedido o restricción de la plataforma) y mantener visibles el tipo de conexión y la dirección IP.
4. IF el dispositivo no tiene ninguna conexión de red, THEN THE Demo de red SHALL mostrar el tipo de conexión "ninguna" y "No disponible" en el SSID y la dirección IP, sin cerrarse.
5. WHEN el usuario pulsa iniciar escaneo BLE, THE Demo BLE SHALL listar los dispositivos detectados con nombre (o "Sin nombre" si no lo anuncian), RSSI en dBm e identificador mediante flutter_blue_plus, y SHALL detener el escaneo automáticamente a los 10 segundos.
6. WHEN el usuario pulsa detener escaneo BLE antes de los 10 segundos, THE Demo BLE SHALL detener el escaneo en un plazo de 500 ms y conservar la lista de dispositivos detectados.
7. WHEN el usuario selecciona un dispositivo BLE, THE Demo BLE SHALL intentar conectar y mostrar el estado de la conexión (conectando, conectado, desconectado o fallido).
8. IF la conexión BLE no se establece en 15 segundos o falla, THEN THE Demo BLE SHALL cancelar el intento, mostrar el estado "fallido" con un mensaje que indique el motivo y permitir reintentar.
9. IF el Bluetooth está apagado, THEN THE Demo BLE SHALL informar al usuario y ofrecer una acción para activarlo o abrir los ajustes, según lo que permita la plataforma.
10. IF el Estado_Permiso requerido para BLE o NFC no es concedido, THEN THE Showcase_App SHALL aplicar el flujo de permisos definido en el Requisito 12.
11. WHEN el usuario pulsa leer NFC, THE Demo NFC SHALL iniciar una sesión mediante nfc_manager y, al detectar una etiqueta, mostrar el tipo de tecnología y los registros NDEF detectados.
12. WHEN el usuario pulsa escribir NFC con un texto de 1 a 500 caracteres, THE Demo NFC SHALL escribir un registro NDEF de texto en la etiqueta detectada y mostrar la confirmación de éxito.
13. IF la etiqueta NFC no se detecta en 30 segundos, o es de solo lectura, o la lectura o escritura falla, THEN THE Demo NFC SHALL finalizar la sesión, mostrar un mensaje que indique el motivo y conservar el texto introducido por el usuario.
14. IF el NFC está desactivado en el dispositivo, THEN THE Demo NFC SHALL informar al usuario y ofrecer abrir los ajustes de NFC.
15. WHERE la plataforma no soporta NFC o BLE, THE Showcase_App SHALL marcar la Tarjeta_Hardware como no soportada o simulada según el Requisito 2.
16. WHEN la Demo BLE o NFC se cierra, THE Showcase_App SHALL detener el escaneo o la sesión activa y cancelar las suscripciones asociadas en un plazo de 500 ms.
17. THE Registro_Seguro SHALL enmascarar el SSID, la dirección IP, el identificador de los dispositivos BLE y el contenido NFC en todos los mensajes de log de las Demos de conectividad.

### Requisito 9: Audio y háptica

**User Story:** Como presentador, quiero grabar y reproducir audio y disparar vibraciones, para mostrar la entrada de audio y la respuesta háptica.

#### Criterios de Aceptación

1. WHEN el usuario inicia la grabación y el Estado_Permiso del micrófono es concedido, THE Demo de audio SHALL grabar con el paquete record y mostrar el nivel en decibelios, con un rango de -160 dB a 0 dB y una resolución de 1 decimal, actualizado al menos 5 veces por segundo.
2. WHEN el usuario detiene la grabación, THE Demo de audio SHALL guardar el archivo en el directorio temporal de la aplicación y habilitar un control de reproducción mediante audioplayers en un plazo de 1 segundo.
3. WHEN el usuario pulsa reproducir sobre una grabación guardada, THE Demo de audio SHALL reproducir el archivo mediante audioplayers y mostrar el estado de reproducción (reproduciendo, en pausa o detenido).
4. IF el usuario deniega el permiso de micrófono, THEN THE Demo de audio SHALL aplicar el flujo de permisos del Requisito 12, no iniciar la grabación y conservar las grabaciones existentes.
5. IF la grabación o la reproducción falla (por ejemplo, micrófono ocupado o archivo inaccesible), THEN THE Demo de audio SHALL mostrar un mensaje de error que indique la causa, devolver los controles al estado inicial y no cerrar la Showcase_App.
6. IF la grabación alcanza la duración máxima de 5 minutos, THEN THE Demo de audio SHALL detener la grabación, guardar el archivo y mostrar un aviso indicando que se alcanzó el límite.
7. THE Demo de háptica SHALL ofrecer tres botones, cada uno con un área táctil mínima de 48 x 48 dp, que invoquen HapticFeedback.vibrate, HapticFeedback.mediumImpact y HapticFeedback.selectionClick respectivamente.
8. WHEN el usuario pulsa un botón de háptica, THE Demo de háptica SHALL ejecutar la respuesta háptica correspondiente y mostrar en pantalla un registro visual del evento con el nombre de la acción.
9. WHERE el dispositivo soporta el paquete vibration, THE Demo de háptica SHALL ofrecer vibración con duración configurable de 50 ms a 2000 ms y un patrón configurable de hasta 10 segmentos.
10. IF el dispositivo no dispone de motor de vibración, THEN THE Demo de háptica SHALL mostrar el texto "Háptica no disponible" y registrar el evento visual en pantalla.
11. WHERE la plataforma es Web o escritorio y no existe Implementacion_Real, THE Demo de háptica SHALL usar la Implementacion_Mock, mostrar la etiqueta "Simulado" y registrar el evento visual en pantalla.
12. WHEN la Demo de audio se cierra, THE Showcase_App SHALL detener la grabación y la reproducción en curso y liberar los recursos en un plazo de 500 ms.

### Requisito 10: Sistema, almacenamiento y periféricos de escritorio

**User Story:** Como presentador, quiero mostrar batería, almacenamiento y periféricos de entrada, para cubrir los componentes de sistema.

#### Criterios de Aceptación

1. WHEN la Demo de batería se abre, THE Demo de batería SHALL mostrar el nivel de batería como un entero de 0 a 100 % y el estado de carga (cargando, descargando, llena o desconocido) obtenidos mediante battery_plus.
2. WHEN el estado de carga o el nivel de batería cambia, THE Demo de batería SHALL actualizar los valores mostrados en un plazo de 2 segundos.
3. IF la plataforma no expone información de batería o battery_plus devuelve un error, THEN THE Demo de batería SHALL mostrar un mensaje que indica el motivo, usar la Implementacion_Mock con la etiqueta "Simulado" y mantener la Showcase_App en ejecución.
4. WHEN el usuario escribe un texto de entre 1 y 1000 caracteres y pulsa guardar, THE Demo de almacenamiento SHALL escribir un archivo con path_provider en el directorio de documentos o en el temporal, según la selección del usuario, y SHALL mostrar una confirmación de éxito.
5. IF el texto está vacío o supera 1000 caracteres cuando el usuario pulsa guardar, THEN THE Demo de almacenamiento SHALL rechazar la operación, mostrar un mensaje que indica el límite permitido y conservar el texto escrito.
6. IF la escritura o la lectura del archivo falla por falta de espacio, permisos del sistema de archivos o error de E/S, THEN THE Demo de almacenamiento SHALL mostrar un mensaje que indica la causa, conservar el contenido previo del archivo y permanecer en ejecución.
7. WHEN el usuario pulsa leer y el archivo existe, THE Demo de almacenamiento SHALL mostrar el contenido del archivo.
8. IF el usuario pulsa leer y el archivo no existe, THEN THE Demo de almacenamiento SHALL mostrar un mensaje que indica que no hay contenido guardado.
9. WHERE la plataforma es Web, THE Demo de almacenamiento SHALL indicar que path_provider no está soportado, usar un almacenamiento en memoria simulado y mostrar la etiqueta "Simulado".
10. WHERE la plataforma es de escritorio o Web, THE Demo de periféricos SHALL mostrar la tecla pulsada y los modificadores activos (Shift, Control, Alt, Meta) en un plazo de 100 ms desde cada evento de teclado, y SHALL mostrar las coordenadas del puntero, el desplazamiento de la rueda del ratón y los clics secundarios.
11. WHEN un evento de puntero es recibido, THE Demo de periféricos SHALL mostrar el tipo de dispositivo de puntero detectado (ratón, trackpad, táctil o stylus).
12. WHERE la plataforma es móvil, THE Demo de periféricos SHALL procesar los eventos de un teclado o ratón externo conectado.
13. IF la plataforma es móvil y no se detecta ningún evento de teclado ni de puntero externo en 10 segundos desde la apertura de la Demo de periféricos, THEN THE Demo de periféricos SHALL mostrar un aviso que indica que no hay periféricos detectados.
14. WHEN la Demo de batería o la Demo de periféricos se cierra, THE Showcase_App SHALL cancelar las suscripciones activas de esa Demo.

### Requisito 11: Integración nativa (Platform Channels, FFI, Plugins Federados, Platform Views)

**User Story:** Como presentador, quiero demos de integración nativa propias, para explicar cómo Flutter se comunica con código Kotlin, Swift y C.

#### Criterios de Aceptación

1. WHEN la Demo de Platform Channels solicita la información del dispositivo en Android o iOS, THE Canal_Dispositivo SHALL devolver el modelo del dispositivo, la versión del sistema operativo y el fabricante como cadenas de texto no vacías, con una implementación en Kotlin y otra en Swift, en un plazo de 2 segundos.
2. IF el Canal_Dispositivo no devuelve respuesta en 2 segundos o devuelve un error, THEN THE Demo SHALL mostrar un mensaje que indica la causa del fallo, conservar los últimos valores mostrados y ofrecer un botón para reintentar.
3. WHEN existe una suscripción activa al Canal_Eventos, THE Canal_Eventos SHALL emitir un valor desde código nativo Kotlin o Swift cada 1 segundo (por ejemplo, un contador o el nivel térmico).
4. WHEN la suscripción al Canal_Eventos se cancela, THE Canal_Eventos SHALL detener la emisión en el código nativo y liberar sus recursos en un plazo de 500 ms.
5. IF el Canal_Dispositivo o el Canal_Eventos no está implementado en la plataforma actual y se lanza MissingPluginException, THEN THE Showcase_App SHALL capturar la excepción, mostrar un valor de la Implementacion_Mock con la etiqueta "Simulado" y mantenerse en ejecución.
6. WHEN el usuario introduce un entero n entre 0 y 90 y pulsa ejecutar, THE Demo de FFI SHALL invocar la función C del Modulo_FFI mediante dart:ffi que calcula el n-ésimo número de Fibonacci y mostrar el resultado junto con el tiempo de ejecución en microsegundos de la función C y de una implementación equivalente en Dart.
7. IF el valor introducido en la Demo de FFI no es un entero entre 0 y 90, THEN THE Demo SHALL rechazar la entrada, mostrar un mensaje que indica el rango válido y no invocar ninguna de las dos implementaciones.
8. WHERE la plataforma es Web, THE Demo de FFI SHALL usar únicamente la implementación en Dart, indicar que dart:ffi no está disponible y mostrar la etiqueta "Simulado".
9. WHEN la Demo de Platform Views se abre en Android o iOS, THE Vista_Nativa SHALL mostrarse mediante AndroidView en Android y UiKitView en iOS, con un color y un texto enviados desde Dart.
10. WHEN el usuario cambia el color o el texto en la Demo de Platform Views, THE Vista_Nativa SHALL reflejar el nuevo valor en un plazo de 500 ms.
11. WHERE la plataforma no soporta Platform Views, THE Demo SHALL mostrar un widget de Flutter equivalente con el mismo color y texto y la etiqueta "Simulado".
12. THE Seccion_Teorica SHALL señalar en la Demo de integración nativa los paquetes del proyecto que son plugins federados (por ejemplo, geolocator o connectivity_plus) y, para cada uno, los paquetes de plataforma que lo componen (interfaz de plataforma e implementaciones por plataforma).
13. WHERE se utilice Pigeon, THE Showcase_App SHALL generar la interfaz tipada entre Dart, Kotlin y Swift a partir de un único archivo de definición.

### Requisito 12: Flujo de permisos

**User Story:** Como presentador, quiero mostrar el ciclo completo de permisos, para explicar la solicitud Just-In-Time y el manejo de denegaciones.

#### Criterios de Aceptación

1. THE Gestor_Permisos SHALL exponer tres operaciones, consultar Estado_Permiso, solicitar permiso y abrir los ajustes de la aplicación, usando permission_handler, y SHALL devolver como resultado de consulta o solicitud exactamente uno de los valores de Estado_Permiso (concedido, denegado, denegado permanentemente, restringido, limitado, no requerido).
2. WHEN el usuario abre una Demo que requiere un permiso cuyo Estado_Permiso es distinto de concedido y de no requerido, THE Showcase_App SHALL mostrar el Dialogo_Justificacion, con el motivo del permiso y las acciones aceptar y rechazar, antes de solicitar el permiso al sistema operativo.
3. WHEN el usuario acepta el Dialogo_Justificacion, THE Gestor_Permisos SHALL solicitar el permiso al sistema operativo y THE Showcase_App SHALL actualizar el Estado_Permiso mostrado en la Demo en un plazo de 1 segundo tras recibir la respuesta del sistema.
4. WHEN el Estado_Permiso resultante de la solicitud es concedido, THE Showcase_App SHALL iniciar la funcionalidad de la Demo sin requerir otra acción del usuario.
5. WHEN el usuario rechaza el Dialogo_Justificacion, THE Showcase_App SHALL volver al Menu_Principal sin solicitar el permiso al sistema operativo y sin modificar el Estado_Permiso.
6. IF el Estado_Permiso es denegado, THEN THE Demo SHALL mostrar un texto que explica qué funcionalidad queda inhabilitada y SHALL ofrecer un botón para volver a solicitar el permiso, manteniendo la Demo abierta sin cerrarse.
7. IF el Estado_Permiso es denegado permanentemente, THEN THE Demo SHALL ocultar el botón de volver a solicitar el permiso y SHALL mostrar un botón que invoque la operación de abrir los ajustes de la aplicación.
8. IF el Estado_Permiso es restringido o limitado, THEN THE Demo SHALL mostrar un aviso que indica la restricción activa y SHALL permitir usar únicamente la funcionalidad que el sistema operativo autoriza.
9. IF la operación de abrir los ajustes de la aplicación falla, THEN THE Showcase_App SHALL mostrar un mensaje de error que indica que los ajustes no pudieron abrirse y SHALL conservar el Estado_Permiso previo.
10. WHEN la Showcase_App vuelve a primer plano tras abrir los ajustes de la aplicación, THE Gestor_Permisos SHALL volver a consultar el Estado_Permiso y THE Showcase_App SHALL actualizar la Demo y la Tarjeta_Hardware correspondiente en un plazo de 1 segundo.
11. THE Showcase_App SHALL solicitar cada permiso únicamente cuando el usuario abre la Demo que lo necesita (Just-In-Time) y SHALL realizar 0 solicitudes de permiso al sistema operativo durante el arranque de la aplicación.
12. THE Showcase_App SHALL incluir una pantalla de depuración de permisos que liste cada permiso usado por las Demos con su nombre y su Estado_Permiso actual.
13. THE Showcase_App SHALL declarar en AndroidManifest.xml únicamente los permisos que usan las Demos incluidas.
14. THE Showcase_App SHALL declarar en Info.plist una cadena de uso no vacía, de entre 1 y 200 caracteres y específica del motivo de uso, para cada permiso solicitado: cámara, micrófono, ubicación mientras se usa, Face ID, Bluetooth, NFC y movimiento.
15. WHERE la plataforma es Web o escritorio, THE Gestor_Permisos SHALL devolver el Estado_Permiso no requerido para los permisos que la plataforma no gestiona mediante permission_handler, y THE Showcase_App SHALL omitir el Dialogo_Justificacion y delegar el aviso al navegador o al sistema operativo.

### Requisito 13: Ciclo de vida, rendimiento y energía

**User Story:** Como desarrollador, quiero que la app libere recursos y limite el consumo, para demostrar buenas prácticas de energía.

#### Criterios de Aceptación

1. WHEN una Demo se elimina (dispose), THE Showcase_App SHALL cancelar todas las StreamSubscription y liberar los controladores asociados (incluidos CameraController y grabadores de audio) en un plazo de 500 ms.
2. WHEN el estado de ciclo de vida de la aplicación cambia a AppLifecycleState.paused, THE Showcase_App SHALL pausar las suscripciones activas a sensores, GPS, cámara y micrófono en un plazo de 500 ms.
3. WHEN el estado de ciclo de vida de la aplicación vuelve a AppLifecycleState.resumed, THE Showcase_App SHALL reanudar, en un plazo de 1 segundo, únicamente las suscripciones que estaban activas antes de la pausa.
4. IF la reanudación de una suscripción falla tras AppLifecycleState.resumed (por ejemplo, por un permiso revocado durante la pausa), THEN THE Demo SHALL mostrar un mensaje con el motivo del fallo, marcar el indicador de suscripción como inactivo y conservar el resto de la interfaz sin cerrarse.
5. THE Showcase_App SHALL usar por defecto la Frecuencia_Muestreo de mayor intervalo (la más baja en muestras por segundo) ofrecida por SensorInterval en cada Demo de sensor, y SHALL elevarla únicamente cuando el usuario la seleccione de forma explícita.
6. WHILE una Demo de sensor está activa, THE Demo SHALL actualizar la interfaz a un máximo de 30 actualizaciones por segundo, descartando o agrupando las muestras adicionales y conservando su orden temporal.
7. WHILE la Demo del acelerómetro está activa en un dispositivo de gama media (definido como un dispositivo con 4 GB de RAM o menos), THE Showcase_App SHALL mantener un tiempo de fotograma inferior a 16 ms en el percentil 95, medido durante una ventana mínima de 30 segundos.
8. WHILE una Demo de sensor está abierta, THE Demo SHALL mostrar un indicador de suscripción activa o inactiva que se actualice en un plazo de 500 ms tras cada cambio de estado de la suscripción.
9. IF un Servicio_Hardware lanza una excepción no controlada, THEN THE Showcase_App SHALL traducirla a un tipo de fallo de dominio, mostrar un mensaje que indique la causa del fallo, conservar el estado previo de la Demo y mantenerse en ejecución sin cerrarse.

### Requisito 14: Seguridad y privacidad

**User Story:** Como responsable de privacidad, quiero que la app minimice los datos y los privilegios, para cumplir con buenas prácticas de seguridad.

#### Criterios de Aceptación

1. WHEN la Showcase_App escribe un mensaje de log que contiene Datos_Sensibles, THE Registro_Seguro SHALL omitir o reemplazar el valor original de los Datos_Sensibles por una máscara, de modo que el mensaje registrado no contenga el valor original en ningún fragmento.
2. THE Showcase_App SHALL evitar el envío de Datos_Sensibles a servicios externos, con la única excepción de la consulta del Fallback_Ubicacion_IP.
3. WHEN el usuario confirma de forma explícita el aviso previo de uso del Fallback_Ubicacion_IP, THE Servicio_GPS SHALL enviar una única petición HTTPS por consulta, con un tiempo de espera máximo de 10 segundos y sin incluir coordenadas, identificadores de dispositivo ni otros Datos_Sensibles en la petición.
4. IF el Fallback_Ubicacion_IP no tiene confirmación del usuario o el usuario rechaza el aviso previo, THEN THE Servicio_GPS SHALL usar la Implementacion_Mock sin realizar ninguna petición de red, y THE Demo SHALL mostrar la etiqueta "Simulado".
5. THE Servicio_Biometria SHALL no almacenar ni transmitir datos biométricos, ni en memoria persistente, ni en logs, ni por red.
6. THE Showcase_App SHALL solicitar únicamente el nivel de privilegio mínimo necesario para cada Demo (por ejemplo, ubicación mientras se usa en lugar de ubicación en segundo plano).
7. THE Showcase_App SHALL almacenar los archivos de cámara y audio solo en el directorio temporal de la aplicación.
8. WHEN el usuario cierra la Demo de cámara o la Demo de audio, THE Showcase_App SHALL eliminar los archivos de cámara y audio generados por esa Demo.
9. WHEN el usuario pulsa "Borrar datos de la demo", THE Showcase_App SHALL eliminar los archivos temporales y los datos guardados por todas las Demos, y mostrar una confirmación de que el borrado finalizó.
10. IF falla la eliminación de uno o más archivos al cerrar una Demo o al pulsar "Borrar datos de la demo", THEN THE Showcase_App SHALL mostrar un mensaje de error que indica que el borrado fue incompleto, conservar la aplicación en ejecución y permitir reintentar la acción.
11. THE Seccion_Teorica SHALL mostrar un resumen de GDPR, CCPA, BIPA, COPPA, Data Safety de Google Play y App Privacy Details de Apple, y la relación de cada uno con los componentes de la app que manejan Datos_Sensibles.
12. THE Showcase_App SHALL mantener las Demos sin dependencias de analítica ni de publicidad.

### Requisito 15: Arquitectura, inyección de dependencias y estado

**User Story:** Como desarrollador, quiero una arquitectura por capas con interfaces abstractas, para sustituir el hardware real por mocks sin cambiar la lógica.

#### Criterios de Aceptación

1. THE Showcase_App SHALL organizar el código en las capas domain, data y presentation, de modo que las capas data y presentation importen la capa domain y la capa domain no importe ni data ni presentation.
2. THE capa domain SHALL definir cada Servicio_Hardware como una interfaz abstracta sin importar paquetes de plugins ni Flutter.
3. THE capa data SHALL proveer exactamente una Implementacion_Real y una Implementacion_Mock por cada Servicio_Hardware.
4. WHEN la Showcase_App se inicia, THE Showcase_App SHALL registrar en get_it una implementación por cada Servicio_Hardware, seleccionando la Implementacion_Mock si el Estado_Disponibilidad del componente es simulado o si "forzar modo simulado" está activado, y la Implementacion_Real en los demás casos.
5. THE Showcase_App SHALL gestionar el estado de cada Demo con Bloc (flutter_bloc), con eventos y estados inmutables.
6. THE capa presentation SHALL depender solo de las interfaces del dominio y no de paquetes de plugins de hardware.
7. THE Servicio_Hardware SHALL devolver sus resultados como Either de fallo de dominio o valor, o como estados de fallo tipados, sin propagar excepciones hacia la capa de presentación.
8. IF una Implementacion_Real captura una excepción de plugin, THEN THE Servicio_Hardware SHALL devolver un fallo de dominio tipado y THE Demo SHALL mostrar un mensaje que indica el motivo del fallo sin cerrarse.
9. WHERE la configuración "forzar modo simulado" está activada, THE Showcase_App SHALL usar la Implementacion_Mock para todos los Servicio_Hardware.
10. WHEN el usuario activa o desactiva "forzar modo simulado" en el Menu_Principal durante la ejecución, THE Showcase_App SHALL reemplazar las implementaciones de todos los Servicio_Hardware por la variante correspondiente, cancelar las suscripciones activas de la implementación anterior y actualizar el Estado_Disponibilidad de las Tarjeta_Hardware en un plazo de 1 segundo.

### Requisito 16: Pruebas

**User Story:** Como desarrollador, quiero pruebas automatizadas con mocks de hardware, para verificar la lógica sin dispositivos físicos.

#### Criterios de Aceptación

1. THE Showcase_App SHALL incluir pruebas unitarias de los Bloc de Biometría, Acelerómetro y GPS usando mocktail para simular los Servicio_Hardware, y cada Bloc SHALL tener al menos una prueba por cada evento definido que verifique la secuencia de estados emitidos en el camino exitoso y al menos una prueba que verifique el estado de fallo tipado cuando el Servicio_Hardware devuelve un fallo.
2. THE Showcase_App SHALL incluir pruebas del Gestor_Permisos que cubran los Estado_Permiso concedido, denegado y denegado permanentemente, y que verifiquen para cada uno que la consulta, la solicitud y la apertura de ajustes devuelven el Estado_Permiso esperado del dominio.
3. THE Showcase_App SHALL incluir pruebas del Selector_Plataforma y de la matriz de soporte que verifiquen, para cada una de las 6 plataformas (Android, iOS, Web, macOS, Windows y Linux) y para cada componente listado en el Requisito 1, que el Estado_Disponibilidad asignado es disponible, simulado o no soportado según la matriz definida.
4. THE Showcase_App SHALL incluir pruebas de widget del Menu_Principal que verifiquen que cada Tarjeta_Hardware muestra el nombre del componente, la etiqueta del Estado_Disponibilidad y el Estado_Permiso, tanto con ancho compacto (menos de 600 dp) como con ancho amplio (600 dp o más).
5. FOR ALL secuencias de muestras del acelerómetro, THE regla de limitación de frecuencia de la interfaz SHALL emitir como máximo 30 actualizaciones en cualquier ventana de 1 segundo y SHALL conservar el orden temporal de las muestras emitidas (propiedad de invariante).
6. FOR ALL cadenas que contengan Datos_Sensibles, THE Registro_Seguro SHALL producir una salida que no contiene el valor original de los Datos_Sensibles (propiedad de enmascaramiento).
7. FOR ALL valores de Estado_Permiso, convertir el valor del plugin a Estado_Permiso del dominio y de nuevo a una etiqueta de texto SHALL producir una etiqueta distinta para cada valor (propiedad de inyectividad).
8. FOR ALL objetos de información de dispositivo, serializar para el Canal_Dispositivo y deserializar SHALL producir un objeto equivalente (propiedad de ida y vuelta).
9. THE Showcase_App SHALL incluir una prueba que verifique que el Modulo_FFI y la implementación en Dart producen el mismo resultado para el mismo conjunto de entradas, incluyendo como mínimo los valores límite 0, 1 y el máximo soportado por la función.
10. WHEN se ejecutan las pruebas, THE pruebas SHALL completarse sin acceder a hardware real ni a la red, usando exclusivamente Implementacion_Mock o dobles de prueba de los Servicio_Hardware.
11. IF una prueba intenta acceder a hardware real o a la red durante su ejecución, THEN THE pruebas SHALL fallar con un error que indique el acceso no permitido, y el resultado global de la ejecución SHALL reportarse como fallido.
12. WHEN se ejecuta el conjunto completo de pruebas unitarias y de widget, THE pruebas SHALL completarse en un máximo de 5 minutos y SHALL reportar el número de pruebas superadas y fallidas.

### Requisito 17: Sección teórica y apoyo a la presentación

**User Story:** Como presentador, quiero una sección informativa alineada con las diapositivas, para pasar de la teoría a la demo sin cambiar de herramienta.

#### Criterios de Aceptación

1. THE Seccion_Teorica SHALL incluir exactamente ocho temas: Platform Channels, FFI, Plugins Federados, Platform Views, estrategias multiplataforma, flujo de permisos, buenas prácticas y seguridad y privacidad.
2. THE Seccion_Teorica SHALL mostrar en cada tema un resumen de entre 50 y 150 palabras, un fragmento de código representativo de entre 3 y 30 líneas y un enlace interno a la Demo relacionada.
3. WHEN el usuario toca el enlace interno de un tema de la Seccion_Teorica, THE Showcase_App SHALL abrir la Demo relacionada en un plazo de 1 segundo.
4. IF la Demo relacionada de un tema tiene Estado_Disponibilidad no soportado en la plataforma actual, THEN THE Showcase_App SHALL mantener al usuario en el tema y mostrar un mensaje que indica el motivo de la falta de soporte.
5. WHEN el usuario abre una Demo, THE Showcase_App SHALL mostrar un acceso visible al tema de la Seccion_Teorica relacionado con esa Demo.
6. WHEN el usuario activa el acceso al tema teórico desde una Demo, THE Showcase_App SHALL abrir el tema correspondiente de la Seccion_Teorica en un plazo de 1 segundo y conservar el estado de la Demo de origen al volver.
7. THE Seccion_Teorica SHALL mostrar una tabla de buenas prácticas con una fila por cada una de estas prácticas: cancelación de suscripciones, Frecuencia_Muestreo, ahorro de energía, manejo de MissingPluginException, no registrar Datos_Sensibles y mínimo privilegio, cada una con una descripción de entre 1 y 3 frases.
8. THE Showcase_App SHALL usar una tipografía de al menos 18 sp en el contenido de las Demos y de la Seccion_Teorica.
9. WHERE el modo de alto contraste está activado, THE Showcase_App SHALL aplicar una paleta de alto contraste con una relación de contraste mínima de 7:1 entre texto y fondo en todas las pantallas, incluidas las Demos y la Seccion_Teorica.
10. WHEN el usuario cambia la selección del modo de alto contraste, THE Showcase_App SHALL aplicar el cambio a la pantalla visible en un plazo de 500 ms y conservar la selección durante la sesión.
11. THE Showcase_App SHALL mostrar en español todos los textos de la interfaz, incluidos los de la Seccion_Teorica, con excepción de nombres propios de tecnologías, paquetes y fragmentos de código.

### Requisito 18: Accesibilidad y multiplataforma de la interfaz

**User Story:** Como usuario, quiero una interfaz accesible y adaptable, para usar la app en móvil, web y escritorio.

#### Criterios de Aceptación

1. THE Showcase_App SHALL proporcionar una etiqueta semántica no vacía, de un máximo de 80 caracteres, a cada Tarjeta_Hardware, a cada botón de las Demos y al Indicador_Acelerometro.
2. WHEN el lector de pantalla del sistema enfoca una Tarjeta_Hardware, THE Showcase_App SHALL anunciar el nombre del componente, el Estado_Disponibilidad y el Estado_Permiso.
3. WHEN el valor del Indicador_Acelerometro cambia, THE Showcase_App SHALL exponer a las tecnologías de asistencia los valores actuales de los ejes X e Y con dos decimales, con una frecuencia máxima de 1 anuncio por segundo.
4. THE Showcase_App SHALL asegurar un área táctil mínima de 48 x 48 dp en cada control interactivo.
5. THE Showcase_App SHALL mantener una relación de contraste mínima de 4.5:1 entre el texto y su fondo en el tema estándar y en el modo de alto contraste.
6. WHERE la plataforma es de escritorio o Web, THE Showcase_App SHALL permitir recorrer con la tecla Tab, en orden visual de izquierda a derecha y de arriba abajo, todas las Tarjeta_Hardware del Menu_Principal y todos los controles interactivos de las Demos.
7. WHERE la plataforma es de escritorio o Web, WHEN el usuario pulsa Enter sobre una Tarjeta_Hardware enfocada, THE Showcase_App SHALL ejecutar la misma acción que el toque descrita en el Requisito 1.
8. WHERE la plataforma es de escritorio o Web, WHEN el usuario pulsa Escape dentro de una Demo o de la Seccion_Teorica, THE Showcase_App SHALL volver a la pantalla anterior.
9. WHILE un control interactivo tiene el foco del teclado, THE Showcase_App SHALL mostrar un indicador de foco visible con una relación de contraste mínima de 3:1 frente al fondo adyacente.
10. THE Showcase_App SHALL compilar sin errores y ejecutarse sin cierres inesperados al abrir el Menu_Principal en Android, iOS, Web, macOS, Windows y Linux.
11. IF una plataforma no admite una función de accesibilidad o de navegación por teclado, THEN THE Showcase_App SHALL mantener todas las acciones del Menu_Principal operables mediante puntero o toque y SHALL mostrar un mensaje que indique la función no disponible.
