import 'package:flutter/material.dart';

import 'package:hardware/core/feature/component_id.dart';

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

/// Orden del menú: Biometría, Acelerómetro y GPS primero (Req. 1.1).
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
];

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
};
