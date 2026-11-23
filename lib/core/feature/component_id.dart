/// Los 21 componentes de hardware del menú principal.
enum ComponentId {
  camera,
  biometrics,
  gps,
  accelerometer,
  gyroscope,
  magnetometer,
  barometer,
  connectivity,
  ble,
  nfc,
  audio,
  haptics,
  lightSensor,
  proximity,
  multiTouch,
  battery,
  storage,
  inputPeripherals,
  platformChannels,
  ffi,
  platformViews,
}

/// Convierte el nombre de un [ComponentId] (lowerCamelCase) a su identificador
/// de feature y nombre de carpeta (snake_case). Función pura.
String featureIdOf(ComponentId id) {
  final name = id.name;
  final buffer = StringBuffer();
  for (var i = 0; i < name.length; i++) {
    final char = name[i];
    if (char.toUpperCase() == char && char.toLowerCase() != char) {
      buffer.write('_');
      buffer.write(char.toLowerCase());
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}
