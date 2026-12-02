import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic proximityTheory = TheoryTopic(
  id: 'proximity',
  title: 'Sensor de proximidad y fusión óptica',
  summary:
      'El sensor de proximidad detecta objetos cercanos a la parte superior '
      'del teléfono para apagar la pantalla durante llamadas. Mientras que los '
      'dispositivos clásicos emplean un emisor infrarrojo dedicado, terminales '
      'modernos utilizan sensores virtuales como Samsung ProToS, que fusionan '
      'la oclusión óptica de luz ambiental (TYPE_LIGHT) y el ángulo de '
      'elevación hacia la oreja (TYPE_ACCELEROMETER) con el canal nativo.',
  codeSnippet:
      'Stream<Result<ProximitySample>> watchDetailed() =>\n'
      '    adaptSensorStream<dynamic, ProximitySample>(\n'
      '      source: _factory,\n'
      '      map: ProximitySample.fromDynamic,\n'
      "      sensorName: 'el sensor de proximidad',\n"
      '    );',
  relatedDemo: ComponentId.proximity,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'Sin plugin externo: EventChannel("hardware/proximity").',
    androidConfig: 'MainActivity.kt: ProximitySensorRegistrar.register(...) (TYPE_PROXIMITY + fusión óptica TYPE_LIGHT).',
    iosConfig: 'Demo enfocada en Android nativo.',
    desktopOrWebNotes: 'Solo disponible en Android.',
    keyFiles: [
      'lib/features/proximity/data/real_proximity_service.dart',
      'android/app/src/main/kotlin/com/example/hardware/ProximitySensorRegistrar.kt',
      'lib/features/proximity/README.md',
    ],
  ),
);

const CodeInsight proximityCodeInsight = CodeInsight(
  id: 'proximity',
  sourcePath: 'lib/features/proximity/data/real_proximity_service.dart',
  snippet: r'''
  @override
  Stream<Result<ProximitySample>> watchDetailed() =>
      adaptSensorStream<dynamic, ProximitySample>(
        source: _factory,
        map: ProximitySample.fromDynamic,
        sensorName: 'el sensor de proximidad',
      );''',
  summaryLabel: 'Código que escucha el EventChannel nativo hardware/proximity con fusión óptica',
  relatedDemo: ComponentId.proximity,
);
