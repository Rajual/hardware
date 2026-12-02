import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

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
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'Sin plugin externo: EventChannel("hardware/light").',
    androidConfig: 'MainActivity.kt: LightSensorRegistrar.register(flutterEngine, applicationContext). Sin permisos.',
    iosConfig: 'iOS no expone API pública para el sensor de luz ambiental.',
    desktopOrWebNotes: 'Solo disponible en Android.',
    keyFiles: [
      'lib/features/light_sensor/data/real_light_sensor_service.dart',
      'android/app/src/main/kotlin/com/example/hardware/LightSensorRegistrar.kt',
      'lib/features/light_sensor/README.md',
    ],
  ),
);

const CodeInsight lightSensorCodeInsight = CodeInsight(
  id: 'light',
  sourcePath: 'lib/features/light_sensor/data/real_light_sensor_service.dart',
  snippet: r'''
  Stream<Result<double>> watch() => adaptSensorStream<dynamic, double>(
    source: _factory,
    map: (e) => e is num && e.isFinite ? e.toDouble() : 0,
    sensorName: 'el sensor de luz',
  );
}''',
  summaryLabel: 'Código que convierte los eventos del sensor de luz en valores de lux',
  relatedDemo: ComponentId.lightSensor,
);
