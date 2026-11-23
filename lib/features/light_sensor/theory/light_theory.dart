import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic lightSensorTheoryTopic = TheoryTopic(
  id: 'light_sensor',
  title: 'Sensor de luz ambiental',
  summary:
      'El sensor fotodiodo de luz ambiental mide la iluminancia incidente sobre '
      'la pantalla en lux (lx) a través del canal nativo TYPE_LIGHT en '
      'Android. Sus lecturas permiten clasificar el entorno luminoso en '
      'oscuro, interior o brillante para ajustar el contraste visual y el '
      'brillo automático, cancelando el EventChannel cuando la vista se pausa '
      'o se destruye.',
  codeSnippet:
      'Stream<Result<double>> watch() => adaptSensorStream<dynamic, double>(\n'
      '  source: _factory,\n'
      '  map: (e) => e is num && e.isFinite ? e.toDouble() : 0,\n'
      "  sensorName: 'el sensor de luz',\n"
      ');',
  relatedDemo: ComponentId.lightSensor,
);
