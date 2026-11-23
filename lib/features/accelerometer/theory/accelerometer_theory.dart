import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';
import 'package:hardware/core/learning/code_insights.dart';

/// Seis buenas prácticas con sensores; cada descripción tiene de 1 a 3 frases (Req. 17.7).
const List<BestPractice> bestPractices = [
  BestPractice(
    'Cancelación de suscripciones',
    'Cancela cada suscripción a sensores y flujos al cerrar la demo o al '
        'pasar a segundo plano. Así evitas fugas de memoria y consumo '
        'innecesario.',
  ),
  BestPractice(
    'Frecuencia de muestreo',
    'Elige la frecuencia más baja que satisfaga la interfaz. Reducir las '
        'lecturas por segundo disminuye la carga de la CPU y la batería.',
  ),
  BestPractice(
    'Ahorro de energía',
    'Detén GPS, cámara y radio cuando no se muestren datos. Prefiere '
        'precisión baja o media si es suficiente para el caso de uso.',
  ),
  BestPractice(
    'Manejo de MissingPluginException',
    'Captura la excepción cuando una plataforma no implementa el canal. '
        'Devuelve un error tipado de no soportado con un mensaje claro y '
        'mantén la aplicación en ejecución.',
  ),
  BestPractice(
    'No registrar Datos_Sensibles',
    'No escribas ubicación, imágenes, audio ni datos biométricos en los '
        'registros. Si es imprescindible mencionarlos, enmascara el valor '
        'antes de registrar.',
  ),
  BestPractice(
    'Mínimo privilegio',
    'Solicita únicamente los permisos que cada demo necesita, en el momento '
        'de usarlos. Por ejemplo, ubicación mientras se usa la app en lugar '
        'de ubicación en segundo plano.',
  ),
];

/// Tema teórico del acelerómetro.
const TheoryTopic accelerometerTheoryTopic = TheoryTopic(
  id: 'accelerometer',
  title: 'Acelerómetro',
  summary:
      'El acelerómetro mide la aceleración propia del dispositivo en los ejes '
      'X, Y y Z en m/s², incluida la aceleración de la gravedad terrestre '
      '(aproximadamente 9.8 m/s² hacia el centro de la Tierra cuando está en '
      'reposo). Permite determinar la inclinación, orientación y detectar '
      'movimientos o sacudidas. Al usar sensores de hardware en Flutter, es '
      'fundamental elegir una tasa de refresco acorde a la necesidad '
      '(SamplingRate.game, ui o normal) para no saturar el bus ni agotar la '
      'batería, y pausar el flujo cuando la app pasa a segundo plano.',
  codeSnippet: '''
StreamSubscription<Result<AccelSample>>? _sub;

void start(AccelerometerService service) {
  _sub = service.watch(SamplingRate.normal).listen((result) {
    result.fold(
      (failure) => print('Error: \${failure.message}'),
      (sample) => print('X: \${sample.x}, Y: \${sample.y}, Z: \${sample.z}'),
    );
  });
}

Future<void> stop() async => _sub?.cancel();''',
  relatedDemo: ComponentId.accelerometer,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'sensors_plus: ^7.1.1',
    androidConfig: 'Sin permisos de runtime en AndroidManifest.xml.',
    iosConfig: 'Info.plist: NSMotionUsageDescription.',
    desktopOrWebNotes: 'No disponible en Web ni Desktop (reporta UnsupportedFailure).',
    keyFiles: [
      'lib/features/accelerometer/data/real_accelerometer_service.dart',
      'lib/features/accelerometer/platform/ios/Info.plist.fragment',
      'lib/features/accelerometer/README.md',
    ],
  ),
);

/// Tema transversal de buenas prácticas asociado al flujo del acelerómetro.
const TheoryTopic bestPracticesTheoryTopic = TheoryTopic(
  id: 'best_practices',
  title: 'Buenas prácticas',
  summary:
      'Trabajar con hardware exige disciplina con los recursos. Cada '
      'suscripción a un sensor se cancela cuando la pantalla se cierra o '
      'la aplicación pasa a segundo plano. La frecuencia de muestreo se '
      'elige según lo que la interfaz necesita, porque pedir más datos de '
      'los que se muestran consume batería. Las excepciones de '
      'plataformas sin implementación se capturan y se traducen a un error '
      'tipado. Los valores sensibles nunca se escriben en los registros. '
      'Por último, se solicita el mínimo privilegio posible. La tabla '
      'siguiente resume estas seis prácticas con una descripción breve de '
      'cada una.',
  codeSnippet:
      'StreamSubscription<AccelEvent>? _sub;\n'
      '\n'
      'void start() {\n'
      '  _sub = accelerometerEventStream(\n'
      '    samplingPeriod: SensorInterval.normalInterval,\n'
      '  ).listen(_onEvent);\n'
      '}\n'
      '\n'
      'Future<void> dispose() async => _sub?.cancel();',
  relatedDemo: ComponentId.accelerometer,
  bestPractices: bestPractices,
);

const accelerometerCodeInsight = CodeInsight(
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
);
