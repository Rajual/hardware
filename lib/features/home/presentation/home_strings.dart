import 'package:flutter/material.dart';

import 'package:hardware/core/foundation/component_id.dart';

/// Categorías de filtrado de la pantalla principal.
enum HomeCategory {
  all('Todos'),
  sensors('Sensores'),
  connectivity('Conectividad'),
  media('Multimedia'),
  input('Entrada'),
  native('Nativo');

  const HomeCategory(this.label);
  final String label;
}

/// Textos en español del menú principal.
abstract final class HomeStrings {
  static const String title = 'Hardware nativo';
  static const String theory = 'Teoría';
  static const String deleteData = 'Borrar datos de la demo';
  static const String unsupportedMessage =
      'No soportado en esta plataforma: la demo no se puede abrir.';
  static const String permissionError = 'No se pudo consultar el permiso.';
  static const String loading = 'Actualizando disponibilidad y permisos';
  static const String refreshHardware = 'Re-analizar dispositivo';
  static const String searchHint =
      'Buscar hardware, sensor o API (ej. FFI, BLE, JNI)...';
  static const String clearFilters = 'Limpiar filtros';
  static const String emptySearchTitle =
      'Ningún módulo coincide con el filtro actual';
  static String hardwareSummary(int available, int total) =>
      '$available de $total sensores y componentes disponibles en este dispositivo';
  static const String keyboardUnavailable =
      'Navegación por teclado no disponible en esta plataforma. '
      'Todas las acciones se pueden usar con el toque.';
}

/// Indica si la plataforma admite navegación por teclado (Web y escritorio).
bool supportsKeyboardNavigation({
  required bool isWeb,
  required TargetPlatform platform,
}) =>
    isWeb ||
    platform == TargetPlatform.macOS ||
    platform == TargetPlatform.windows ||
    platform == TargetPlatform.linux;

/// Orden del menú: Biometría, Acelerómetro y GPS primero.
const List<ComponentId> homeOrder = [
  ComponentId.biometrics,
  ComponentId.accelerometer,
  ComponentId.gps,
  ComponentId.camera,
  ComponentId.gyroscope,
  ComponentId.magnetometer,
  ComponentId.barometer,
  ComponentId.connectivity,
  ComponentId.ble,
  ComponentId.nfc,
  ComponentId.audio,
  ComponentId.haptics,
  ComponentId.lightSensor,
  ComponentId.proximity,
  ComponentId.multiTouch,
  ComponentId.battery,
  ComponentId.storage,
  ComponentId.inputPeripherals,
  ComponentId.platformChannels,
  ComponentId.ffi,
  ComponentId.platformViews,
  ComponentId.temperature,
];

/// Categoría de cada componente en el riel de filtros.
HomeCategory componentCategory(ComponentId id) => switch (id) {
  ComponentId.accelerometer ||
  ComponentId.gyroscope ||
  ComponentId.magnetometer ||
  ComponentId.barometer ||
  ComponentId.lightSensor ||
  ComponentId.proximity ||
  ComponentId.temperature => HomeCategory.sensors,
  ComponentId.gps ||
  ComponentId.connectivity ||
  ComponentId.ble ||
  ComponentId.nfc ||
  ComponentId.battery => HomeCategory.connectivity,
  ComponentId.camera ||
  ComponentId.audio ||
  ComponentId.biometrics ||
  ComponentId.storage => HomeCategory.media,
  ComponentId.haptics ||
  ComponentId.multiTouch ||
  ComponentId.inputPeripherals => HomeCategory.input,
  ComponentId.platformChannels ||
  ComponentId.ffi ||
  ComponentId.platformViews => HomeCategory.native,
};

/// Etiqueta técnica corta (eyebrow) de cada tarjeta en el catálogo.
String componentCategoryEyebrow(ComponentId id) => switch (id) {
  ComponentId.biometrics => 'SEGURIDAD · TEE',
  ComponentId.accelerometer => 'SENSOR INERCIAL',
  ComponentId.gps => 'UBICACIÓN · GNSS',
  ComponentId.camera => 'ÓPTICA · CMOS',
  ComponentId.gyroscope => 'SENSOR INERCIAL',
  ComponentId.magnetometer => 'CAMPO MAGNÉTICO',
  ComponentId.barometer => 'PRESIÓN · ALTITUD',
  ComponentId.connectivity => 'RED · ENLACE L2/L3',
  ComponentId.ble => 'RADIO 2.4 GHZ · GATT',
  ComponentId.nfc => 'CAMPO RF 13.56 MHZ',
  ComponentId.audio => 'ACÚSTICA · PCM/AAC',
  ComponentId.haptics => 'ACTUADOR LRA / ERM',
  ComponentId.lightSensor => 'FOTOMETRÍA · LUX',
  ComponentId.proximity => 'FUSIÓN ÓPTICA · IR',
  ComponentId.multiTouch => 'DIGITIZADOR · VSYNC',
  ComponentId.battery => 'TELEMETRÍA LI-ION',
  ComponentId.storage => 'SANDBOX · I/O LOCAL',
  ComponentId.inputPeripherals => 'HID · TECLADO Y PUNTERO',
  ComponentId.platformChannels => 'PIGEON · DIRECT JNI',
  ComponentId.ffi => 'DART:FFI · FFIGEN C',
  ComponentId.platformViews => 'COMPOSICIÓN HÍBRIDA',
  ComponentId.temperature => 'TÉRMICO · FFI + CANAL',
};

/// Subtítulo técnico conciso de 1 línea para cada tarjeta.
String componentSubtitle(ComponentId id) => switch (id) {
  ComponentId.biometrics => 'Huella dactilar, Face ID y enclave seguro',
  ComponentId.accelerometer => 'Fuerza g en ejes X, Y, Z y nivel de burbuja',
  ComponentId.gps => 'Posicionamiento satelital, rastro y respaldo IP',
  ComponentId.camera => 'Vista previa con retícula, foto, video y zoom',
  ComponentId.gyroscope => 'Velocidad angular (rad/s) y horizonte vectorial',
  ComponentId.magnetometer => 'Brújula azimutal y detector ferromagnético (µT)',
  ComponentId.barometer => 'Presión atmosférica (hPa) y altímetro con tara 0 m',
  ComponentId.connectivity => 'Transporte activo (Wi-Fi/Celular) e IP local',
  ComponentId.ble => 'Escaneo de balizas Bluetooth LE, RSSI y conexión',
  ComponentId.nfc => 'Lectura e inspección de etiquetas NDEF cercanas',
  ComponentId.audio => 'Grabación en sandbox temporal, vúmetro dB y playback',
  ComponentId.haptics => 'Patrones de impacto y reto de impulsos táctiles',
  ComponentId.lightSensor => 'Iluminancia ambiental en lux vía EventChannel',
  ComponentId.proximity => 'Detección continua con fusión óptica ProToS',
  ComponentId.multiTouch => 'Punteros simultáneos y medición de Hz de pantalla',
  ComponentId.battery => 'Carga, estado y simulador de autonomía por muestreo',
  ComponentId.storage => 'Persistencia atómica y purga en sandbox privado',
  ComponentId.inputPeripherals => 'Inspector de eventos de teclado, ratón y stylus',
  ComponentId.platformChannels => 'MethodChannel, EventChannel y benchmark Direct JNI',
  ComponentId.ffi => 'Biblioteca C nativa con ffigen y modo Isolate.run',
  ComponentId.platformViews => 'AndroidView y UiKitView incrustados en Flutter',
  ComponentId.temperature => 'Termómetro y estado térmico vía FFI + MethodChannel',
};

/// Nombre visible de cada componente.
String componentName(ComponentId id) => switch (id) {
  ComponentId.camera => 'Cámara',
  ComponentId.biometrics => 'Biometría',
  ComponentId.gps => 'GPS',
  ComponentId.accelerometer => 'Acelerómetro',
  ComponentId.gyroscope => 'Giroscopio',
  ComponentId.magnetometer => 'Magnetómetro',
  ComponentId.barometer => 'Barómetro',
  ComponentId.connectivity => 'Red',
  ComponentId.ble => 'Bluetooth LE',
  ComponentId.nfc => 'NFC',
  ComponentId.audio => 'Audio',
  ComponentId.haptics => 'Háptica',
  ComponentId.lightSensor => 'Sensor de luz',
  ComponentId.proximity => 'Proximidad',
  ComponentId.multiTouch => 'Multi-touch y refresco',
  ComponentId.battery => 'Batería',
  ComponentId.storage => 'Almacenamiento',
  ComponentId.inputPeripherals => 'Periféricos de entrada',
  ComponentId.platformChannels => 'Platform Channels',
  ComponentId.ffi => 'FFI',
  ComponentId.platformViews => 'Platform Views',
  ComponentId.temperature => 'Temperatura',
};

/// Icono de cada componente.
IconData componentIcon(ComponentId id) => switch (id) {
  ComponentId.camera => Icons.photo_camera,
  ComponentId.biometrics => Icons.fingerprint,
  ComponentId.gps => Icons.location_on,
  ComponentId.accelerometer => Icons.speed,
  ComponentId.gyroscope => Icons.screen_rotation,
  ComponentId.magnetometer => Icons.explore,
  ComponentId.barometer => Icons.compress,
  ComponentId.connectivity => Icons.wifi,
  ComponentId.ble => Icons.bluetooth,
  ComponentId.nfc => Icons.nfc,
  ComponentId.audio => Icons.mic,
  ComponentId.haptics => Icons.vibration,
  ComponentId.lightSensor => Icons.light_mode,
  ComponentId.proximity => Icons.sensors,
  ComponentId.multiTouch => Icons.touch_app,
  ComponentId.battery => Icons.battery_full,
  ComponentId.storage => Icons.folder,
  ComponentId.inputPeripherals => Icons.keyboard,
  ComponentId.platformChannels => Icons.swap_horiz,
  ComponentId.ffi => Icons.memory,
  ComponentId.platformViews => Icons.view_in_ar,
  ComponentId.temperature => Icons.thermostat,
};
