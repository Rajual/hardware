# Hardware - Explorador y Laboratorio de Hardware Nativo en Flutter

Aplicación multiplataforma (Android, iOS, Web, macOS, Windows, Linux) diseñada como referencia y catálogo de demostración para interactuar con sensores y capacidades de hardware nativo de forma reactiva, accesible y desacoplada.

El proyecto implementa una **Arquitectura Feature-First**, donde cada una de las 21 capacidades de hardware está encapsulada en un módulo vertical completamente autocontenido (`lib/features/<feature_id>/`).

---

## 21 Capacidades y Módulos de Hardware

| Feature | Descripción | Plataformas Principales |
| :--- | :--- | :--- |
| **`biometrics`** | Huella dactilar, Face ID y enclaves seguros vía `local_auth` | Android, iOS, macOS, Windows |
| **`accelerometer`** | Fuerza g en ejes X, Y, Z con filtrado y calibración | Android, iOS |
| **`gps`** | Posicionamiento por satélite y geolocalización IP de respaldo | Android, iOS, Web, macOS, Windows |
| **`camera`** | Vista previa en vivo, fotos, video, zoom y control de flash | Android, iOS, Web, macOS |
| **`gyroscope`** | Velocidad de rotación angular en rad/s | Android, iOS |
| **`magnetometer`** | Campo magnético ambiental y brújula en microteslas (µT) | Android, iOS |
| **`barometer`** | Presión atmosférica ambiental en hectopascales (hPa) | Android, iOS |
| **`connectivity`** | Tipo de conectividad (Wi-Fi, Celular, Ethernet) y estado de enlace | Todas |
| **`ble`** | Escaneo y descubrimiento de periféricos Bluetooth Low Energy | Android, iOS, macOS, Windows, Linux |
| **`nfc`** | Lectura y emisión de etiquetas NDEF y transceive nativo | Android, iOS |
| **`audio`** | Grabación y reproducción de audio con monitoreo en dB | Todas |
| **`haptics`** | Retroalimentación háptica (impactos ligeros, medios y pesados) | Android, iOS |
| **`light_sensor`** | Nivel de iluminancia ambiental en lux | Android |
| **`proximity`** | Detección binaria de presencia y proximidad | Android |
| **`multi_touch`** | Puntos táctiles múltiples, gestos simultáneos y punteros | Todas |
| **`battery`** | Nivel de carga porcentual y estado de la batería | Android, iOS, macOS, Windows, Linux |
| **`storage`** | Almacenamiento local, cuotas de espacio y sistema de archivos | Android, iOS, macOS, Windows, Linux |
| **`input_peripherals`** | Teclado físico, ratón, punteros y atajos de accesibilidad | Todas |
| **`platform_channels`** | Canales de plataforma estándar (`MethodChannel`, `EventChannel`) | Android, iOS |
| **`ffi`** | Interoperabilidad con bibliotecas dinámicas nativas C/C++ vía Dart FFI | Android, iOS, macOS, Windows, Linux |
| **`platform_views`** | Vistas nativas incrustadas en el árbol de Flutter (`AndroidView`, `UiKitView`) | Android, iOS |

---

## Arquitectura del Proyecto (Feature-First)

Cada módulo en `lib/features/<feature>/` incluye:
- **`domain/`**: Interfaces de servicio y modelos de dominio en Dart puro (cero dependencias de UI).
- **`data/`**: Implementaciones reales de plugins de hardware y mapeo de excepciones a fallos tipados (`HardwareFailure`).
- **`presentation/`**: BloCs (`flutter_bloc`), estados inmutables y vistas accesibles adaptadas a WCAG AA.
- **`theory/`**: Lecciones interactivas y fragmentos de código de referencia.
- **`platform/`**: Fragmentos de configuración para `AndroidManifest.xml` e `Info.plist`.
- **`<feature>_feature.dart`**: Manifiesto (`FeatureManifest`) con metadata, matriz de soporte e inyección diferida.
- **`README.md`**: Guía paso a paso para reutilizar el módulo en proyectos externos.

Para más detalles, consulta la [Guía de Arquitectura Feature-First](docs/feature-first-guide.md).

---

## Comandos Útiles

### Ejecución de Pruebas y Análisis
```bash
# Ejecutar análisis estático
flutter analyze

# Ejecutar suite completa de pruebas
flutter test

# Validar portabilidad e independencia de los 21 features
dart run tool/check_feature_portability.dart

# Verificar sincronización de permisos de plataforma
dart run tool/sync_platform_declarations.dart
```

### Ejecutar la Aplicación
```bash
flutter run
```
