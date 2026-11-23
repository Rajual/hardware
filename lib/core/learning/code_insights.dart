import 'package:hardware/core/feature/component_id.dart';

/// Fragmento real de código de la app que ilustra cómo funciona un hardware.
///
/// [snippet] debe aparecer, tras normalizar espacios, dentro del archivo
/// [sourcePath]. Una prueba arquitectónica lo verifica para que la
/// documentación no se desfase del código.
class CodeInsight {
  const CodeInsight({
    required this.id,
    required this.sourcePath,
    required this.snippet,
    required this.summaryLabel,
    required this.relatedDemo,
  });

  /// Identificador estable del fragmento (se usa en los mensajes de prueba).
  final String id;

  /// Ruta del archivo de origen, relativa a la raíz del proyecto.
  final String sourcePath;

  /// Texto copiado literalmente del archivo de origen.
  final String snippet;

  /// Etiqueta semántica que resume qué hace el fragmento.
  final String summaryLabel;

  /// Demo a la que pertenece el fragmento.
  final ComponentId relatedDemo;
}

/// Fragmentos de la fase 1: acelerómetro, GPS y luz.
const List<CodeInsight> kCodeInsights = [
  CodeInsight(
    id: 'accelerometer',
    sourcePath: 'lib/features/accelerometer/data/real_accelerometer_service.dart',
    snippet: '''
      final events = _factory(Duration(milliseconds: rate.milliseconds));
      await for (final e in events) {
        yield right(AccelSample(x: e.x, y: e.y, z: e.z, at: _clock()));''',
    summaryLabel:
        'Código que lee los eventos del acelerómetro y los convierte en '
        'muestras con los ejes X, Y y Z',
    relatedDemo: ComponentId.accelerometer,
  ),
  CodeInsight(
    id: 'gps',
    sourcePath: 'lib/features/gps/data/real_gps_service.dart',
    snippet: '''
    final stream = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: _toAccuracy(accuracy),
        distanceFilter: clampDistanceFilter(distanceFilterMeters),
      ),
    );''',
    summaryLabel:
        'Código que abre el flujo de posiciones del GPS con una precisión y '
        'un filtro de distancia',
    relatedDemo: ComponentId.gps,
  ),
  CodeInsight(
    id: 'light',
    sourcePath: 'lib/features/light_sensor/data/real_light_sensor_service.dart',
    snippet: '''
  @override
  Stream<Result<double>> watch() => adaptSensorStream<dynamic, double>(
    source: _factory,
    map: (e) => e is num && e.isFinite ? e.toDouble() : 0,
    sensorName: 'el sensor de luz',
  );''',
    summaryLabel:
        'Código que convierte los eventos del sensor de luz en valores de '
        'lux',
    relatedDemo: ComponentId.lightSensor,
  ),
];

/// Fragmento de [demo], o `null` si aún no tiene.
CodeInsight? codeInsightFor(ComponentId demo) {
  for (final insight in kCodeInsights) {
    if (insight.relatedDemo == demo) return insight;
  }
  return null;
}
