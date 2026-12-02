import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic magnetometerTheory = TheoryTopic(
  id: 'magnetometer',
  title: 'Magnetómetro',
  summary:
      'El magnetómetro mide la intensidad y dirección del campo magnético '
      'ambiental en microteslas (µT) a lo largo de los ejes X, Y y Z del '
      'dispositivo. Combinando las componentes horizontales mediante la '
      'función arcotangente (atan2) se obtiene el acimut magnético respecto '
      'al norte terrestre para implementar brújulas digitales, teniendo en '
      'cuenta posibles interferencias ferromagnéticas cercanas.',
  codeSnippet:
      'Stream<Result<MagnetometerSample>> watch(SamplingRate rate) =>\n'
      '    adaptSensorStream<MagnetometerEvent, MagnetometerSample>(\n'
      '      source: () => _factory(Duration(milliseconds: rate.milliseconds)),\n'
      '      map: (e) => MagnetometerSample(x: e.x, y: e.y, z: e.z, at: _clock()),\n'
      "      sensorName: 'el magnetómetro',\n"
      '    );',
  relatedDemo: ComponentId.magnetometer,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'sensors_plus: ^7.1.1',
    androidConfig: 'Sin permisos de runtime en AndroidManifest.xml.',
    iosConfig: 'Info.plist: NSMotionUsageDescription.',
    desktopOrWebNotes: 'Solo disponible en Android e iOS.',
    keyFiles: [
      'lib/features/magnetometer/data/real_magnetometer_service.dart',
      'lib/features/magnetometer/platform/ios/Info.plist.fragment',
      'lib/features/magnetometer/README.md',
    ],
  ),
);

const CodeInsight magnetometerCodeInsight = CodeInsight(
  id: 'magnetometer',
  sourcePath: 'lib/features/magnetometer/data/real_magnetometer_service.dart',
  snippet: r'''
  Stream<Result<MagnetometerSample>> watch(SamplingRate rate) =>
      adaptSensorStream<MagnetometerEvent, MagnetometerSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => MagnetometerSample(x: e.x, y: e.y, z: e.z, at: _clock()),
        sensorName: 'el magnetómetro',
      );''',
  summaryLabel: 'Código que lee el campo magnético ambiental en microteslas (µT)',
  relatedDemo: ComponentId.magnetometer,
);
