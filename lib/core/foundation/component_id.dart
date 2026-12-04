

/// Los 22 componentes de hardware del menú principal.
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
  temperature,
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

const String homePath = '/';
const String permissionsPath = '/permissions';
const String theoryPathBase = '/theory';

/// Ruta de la demo de [id].
String demoPath(ComponentId id) => '/demo/${id.name}';

/// Ruta de la teoría, opcionalmente desplazada al tema [topicId].
String theoryPath([String? topicId]) =>
    topicId == null ? theoryPathBase : '$theoryPathBase?topic=$topicId';
