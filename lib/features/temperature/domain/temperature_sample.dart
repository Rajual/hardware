/// Estado térmico normalizado del dispositivo.
enum DeviceThermalState {
  nominal,
  fair,
  serious,
  critical,
  unknown,
}

/// Fuente nativa desde la que se obtuvo la lectura térmica.
enum TemperatureSource {
  batterySensor,
  ambientSensor,
  thermalZoneFfi,
  processInfoThermal,
  webComputePressure,
}

/// Clasifica una temperatura en °C en su estado térmico estándar.
DeviceThermalState classifyTemperatureCelsius(double c) {
  if (c < 45) return DeviceThermalState.nominal;
  if (c < 60) return DeviceThermalState.fair;
  if (c < 75) return DeviceThermalState.serious;
  return DeviceThermalState.critical;
}

/// Lectura térmica puntual del dispositivo.
class TemperatureSample {
  const TemperatureSample({
    required this.thermalState,
    required this.source,
    required this.timestamp,
    this.celsius,
    this.latencyMicros,
  });

  /// Temperatura en grados Celsius, o `null` si la plataforma solo expone estado térmico.
  final double? celsius;

  /// Nivel térmico reportado por el sistema operativo o calculado desde °C.
  final DeviceThermalState thermalState;

  /// Origen nativo de la medición (MethodChannel, FFI o Web).
  final TemperatureSource source;

  /// Latencia de la invocación nativa medida en microsegundos.
  final int? latencyMicros;

  /// Marca temporal de la lectura.
  final DateTime timestamp;
}
