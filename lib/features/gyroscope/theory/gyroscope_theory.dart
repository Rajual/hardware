import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic gyroscopeTheory = TheoryTopic(
  id: 'gyroscope',
  title: 'Giroscopio',
  summary:
      'El giroscopio MEMS mide la velocidad angular de rotación instantánea en '
      'los tres ejes espaciales (X, Y, Z) expresada en radianes por segundo '
      '(rad/s). A diferencia del acelerómetro, no es afectado por la gravedad '
      'estática y permite detectar giros rápidos sobre la muñeca, estabilizar '
      'cámaras y complementar la orientación espacial mediante fusión de '
      'sensores con bajo retardo.',
  codeSnippet:
      'Stream<Result<GyroscopeSample>> watch(SamplingRate rate) =>\n'
      '    adaptSensorStream<GyroscopeEvent, GyroscopeSample>(\n'
      '      source: () => _factory(Duration(milliseconds: rate.milliseconds)),\n'
      '      map: (e) => GyroscopeSample(x: e.x, y: e.y, z: e.z, at: _clock()),\n'
      "      sensorName: 'el giroscopio',\n"
      '    );',
  relatedDemo: ComponentId.gyroscope,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'sensors_plus: ^7.1.1',
    androidConfig: 'Sin permisos de runtime en AndroidManifest.xml.',
    iosConfig: 'Info.plist: NSMotionUsageDescription.',
    desktopOrWebNotes: 'Solo disponible en Android e iOS.',
    keyFiles: [
      'lib/features/gyroscope/data/real_gyroscope_service.dart',
      'lib/features/gyroscope/platform/ios/Info.plist.fragment',
      'lib/features/gyroscope/README.md',
    ],
  ),
);

const CodeInsight gyroscopeCodeInsight = CodeInsight(
  id: 'gyroscope',
  sourcePath: 'lib/features/gyroscope/data/real_gyroscope_service.dart',
  snippet: r'''
  Stream<Result<GyroscopeSample>> watch(SamplingRate rate) =>
      adaptSensorStream<GyroscopeEvent, GyroscopeSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => GyroscopeSample(x: e.x, y: e.y, z: e.z, at: _clock()),
        sensorName: 'el giroscopio',
      );''',
  summaryLabel: 'Código que adapta el stream del giroscopio a muestras angulares en rad/s',
  relatedDemo: ComponentId.gyroscope,
);
