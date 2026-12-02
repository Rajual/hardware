import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic barometerTheory = TheoryTopic(
  id: 'barometer',
  title: 'Barómetro',
  summary:
      'El barómetro mide la presión atmosférica absoluta en hectopascales (hPa) '
      'o milibares. Permite inferir tendencias meteorológicas a corto plazo y '
      'calcular variaciones de altitud relativa con precisión de centímetros '
      'mediante la fórmula barométrica internacional. Como no todos los '
      'teléfonos incluyen un sensor de presión físico (TYPE_PRESSURE), la '
      'sonda de hardware verifica su presencia antes de habilitar la demo.',
  codeSnippet:
      'Stream<Result<BarometerSample>> watch(SamplingRate rate) =>\n'
      '    adaptSensorStream<BarometerEvent, BarometerSample>(\n'
      '      source: () => _factory(Duration(milliseconds: rate.milliseconds)),\n'
      '      map: (e) => BarometerSample(hectopascals: e.pressure, at: _clock()),\n'
      "      sensorName: 'el barómetro',\n"
      '    );',
  relatedDemo: ComponentId.barometer,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'sensors_plus: ^7.1.1',
    androidConfig: 'Sin permisos de runtime en AndroidManifest.xml.',
    iosConfig: 'Info.plist: NSMotionUsageDescription.',
    desktopOrWebNotes: 'Solo disponible en Android e iOS con sensor de presión.',
    keyFiles: [
      'lib/features/barometer/data/real_barometer_service.dart',
      'lib/features/barometer/platform/ios/Info.plist.fragment',
      'lib/features/barometer/README.md',
    ],
  ),
);

const CodeInsight barometerCodeInsight = CodeInsight(
  id: 'barometer',
  sourcePath: 'lib/features/barometer/data/real_barometer_service.dart',
  snippet: r'''
  Stream<Result<BarometerSample>> watch(SamplingRate rate) =>
      adaptSensorStream<BarometerEvent, BarometerSample>(
        source: () => _factory(Duration(milliseconds: rate.milliseconds)),
        map: (e) => BarometerSample(hectopascals: e.pressure, at: _clock()),
        sensorName: 'el barómetro',
      );''',
  summaryLabel: 'Código que adapta el flujo del barómetro a lecturas en hectopascales (hPa)',
  relatedDemo: ComponentId.barometer,
);
