import '../../domain/entities/component_id.dart';
import '../../domain/entities/theory_topic.dart';

/// Contenido de la sección teórica (Req. 17.1, 17.2, 17.7, 14.11, 11.12).
///
/// Todos los textos están en español; los nombres de tecnologías, paquetes y
/// fragmentos de código se mantienen en su forma original (Req. 17.11).
const List<TheoryTopic> theoryTopics = [
  TheoryTopic(
    id: 'platform_channels',
    title: 'Platform Channels',
    summary:
        'Los Platform Channels permiten que Dart intercambie mensajes con el '
        'código nativo de cada plataforma, escrito en Kotlin para Android o '
        'en Swift para iOS. Un MethodChannel resuelve llamadas de petición y '
        'respuesta, como pedir el modelo del dispositivo. Un EventChannel '
        'expone un flujo continuo de valores emitidos desde el lado nativo. '
        'Los mensajes viajan serializados con el códec estándar, así que '
        'solo se admiten tipos simples. Si una plataforma no implementa el '
        'canal, Flutter lanza MissingPluginException y conviene capturarla '
        'para informar que no hay soporte. Cancelar la suscripción debe '
        'detener la emisión nativa y liberar sus recursos.',
    codeSnippet:
        "const channel = MethodChannel('hardware/device_info');\n"
        '\n'
        'Future<String> readModel() async {\n'
        '  try {\n'
        "    final model = await channel.invokeMethod<String>('getModel');\n"
        "    return model ?? 'desconocido';\n"
        '  } on MissingPluginException {\n'
        "    return 'no soportado';\n"
        '  }\n'
        '}',
    relatedDemo: ComponentId.platformChannels,
  ),
  TheoryTopic(
    id: 'ffi',
    title: 'FFI',
    summary:
        'La interfaz de funciones foráneas, dart:ffi, permite llamar '
        'directamente a funciones escritas en C sin pasar por mensajes '
        'asíncronos. Se carga la biblioteca dinámica, se busca el símbolo '
        'por su nombre y se convierte a una función de Dart con asFunction. '
        'Es útil para cálculos intensivos o para reutilizar bibliotecas '
        'existentes, porque la llamada es síncrona y con poca sobrecarga. '
        'La demo compara el tiempo de una función C que calcula Fibonacci '
        'con el de una versión en Dart. En Web dart:ffi no está disponible, '
        'por lo que solo se mide la implementación en Dart y se indica que '
        'no hubo comparación con la parte nativa.',
    codeSnippet:
        "final lib = DynamicLibrary.open('libfibonacci.so');\n"
        '\n'
        'typedef _CFib = Int64 Function(Int32 n);\n'
        'typedef _DartFib = int Function(int n);\n'
        '\n'
        'final fib = lib.lookupFunction<_CFib, _DartFib>(\n'
        "  'fibonacci',\n"
        ');\n'
        '\n'
        'final result = fib(40);',
    relatedDemo: ComponentId.ffi,
  ),
  TheoryTopic(
    id: 'federated_plugins',
    title: 'Plugins federados',
    summary:
        'Un plugin federado divide su funcionalidad en varios paquetes: la '
        'interfaz de plataforma, que define el contrato común, el paquete '
        'de aplicación, que expone la API pública, y una implementación por '
        'cada plataforma. Así, cada equipo puede añadir soporte para una '
        'plataforma nueva sin modificar el paquete original. En este '
        'proyecto geolocator y connectivity_plus son plugins federados. Por '
        'ejemplo, geolocator se apoya en geolocator_platform_interface, '
        'geolocator_android, geolocator_apple y geolocator_web. Al '
        'compilar, Flutter registra automáticamente la implementación que '
        'corresponde a la plataforma actual.',
    codeSnippet:
        'abstract class GeolocatorPlatform extends PlatformInterface {\n'
        '  static GeolocatorPlatform _instance = MethodChannelGeolocator();\n'
        '\n'
        '  static set instance(GeolocatorPlatform value) {\n'
        '    PlatformInterface.verify(value, _token);\n'
        '    _instance = value;\n'
        '  }\n'
        '\n'
        '  Future<Position> getCurrentPosition();\n'
        '}',
    relatedDemo: ComponentId.platformChannels,
  ),
  TheoryTopic(
    id: 'platform_views',
    title: 'Platform Views',
    summary:
        'Las Platform Views incrustan un componente de interfaz nativo '
        'dentro del árbol de widgets de Flutter. En Android se usa '
        'AndroidView y en iOS UiKitView, indicando un viewType registrado '
        'en el código nativo y unos parámetros de creación que se envían '
        'desde Dart, como el color y el texto. Son útiles para mapas, '
        'reproductores de video o vistas web que no existen en Flutter. '
        'Tienen un costo de rendimiento mayor que un widget normal, porque '
        'hay que componer dos motores de dibujo. Donde la plataforma no las '
        'soporta, la demo informa que no están disponibles.',
    codeSnippet:
        'Widget build(BuildContext context) {\n'
        '  if (Platform.isAndroid) {\n'
        '    return const AndroidView(\n'
        "      viewType: 'hardware/native_view',\n"
        "      creationParams: {'color': 0xFF2196F3, 'text': 'Hola'},\n"
        '      creationParamsCodec: StandardMessageCodec(),\n'
        '    );\n'
        '  }\n'
        '  return const Text(\'No soportado\');\n'
        '}',
    relatedDemo: ComponentId.platformViews,
  ),
  TheoryTopic(
    id: 'cross_platform',
    title: 'Estrategias multiplataforma',
    summary:
        'Una app multiplataforma debe decidir qué hacer cuando una '
        'capacidad no existe en el sistema actual. Esta aplicación usa una '
        'matriz de soporte que asigna a cada componente y plataforma un '
        'estado: disponible o no soportado. Además, una sonda comprueba en '
        'ejecución que el hardware responde dentro de un plazo, y si '
        'falla la demo se marca como no soportada. Todas las '
        'implementaciones viven detrás de la misma interfaz de dominio, '
        'de modo que la interfaz no depende de la plataforma y siempre '
        'trabaja con datos reales del dispositivo o con un error tipado '
        'que explica por qué no se pudo leer.',
    codeSnippet:
        'Availability resolve({\n'
        '  required Availability matrixValue,\n'
        '  required ProbeOutcome probe,\n'
        '}) {\n'
        '  if (probe != ProbeOutcome.ok ||\n'
        '      matrixValue == Availability.unsupported) {\n'
        '    return Availability.unsupported;\n'
        '  }\n'
        '  return matrixValue;\n'
        '}',
    relatedDemo: ComponentId.battery,
  ),
  TheoryTopic(
    id: 'permission_flow',
    title: 'Flujo de permisos',
    summary:
        'Un buen flujo de permisos solicita el acceso en el momento en que '
        'se necesita, no al abrir la aplicación. Primero se consulta el '
        'estado actual. Si es denegado, se muestra una justificación en '
        'español que explica para qué se usará el permiso y se vuelve a '
        'preguntar. Si está bloqueado de forma permanente, o restringido '
        'por el sistema, solo queda guiar al usuario a los ajustes. '
        'Mientras el permiso no esté concedido, la demo no inicia la '
        'captura ni la lectura. Conviene pedir siempre el nivel mínimo, por '
        'ejemplo ubicación mientras se usa la app en lugar de ubicación en '
        'segundo plano.',
    codeSnippet:
        'Future<PermissionState> ensure(Permission permission) async {\n'
        '  var status = await permission.status;\n'
        '  if (status.isDenied) {\n'
        '    status = await permission.request();\n'
        '  }\n'
        '  if (status.isPermanentlyDenied) {\n'
        '    await openAppSettings();\n'
        '  }\n'
        '  return mapStatus(status);\n'
        '}',
    relatedDemo: ComponentId.camera,
  ),
  TheoryTopic(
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
  ),
  TheoryTopic(
    id: 'privacy',
    title: 'Seguridad y privacidad',
    summary:
        'Las aplicaciones que usan hardware manejan datos sensibles como '
        'ubicación, imágenes, audio y datos biométricos. Por eso esta app '
        'minimiza lo que recoge: no incluye analítica ni publicidad, guarda '
        'los archivos de cámara y audio solo en el directorio temporal y '
        'permite borrarlos desde la opción Borrar datos de la demo. Las '
        'coordenadas se ocultan por defecto y los registros enmascaran '
        'cualquier valor sensible. La única petición de red con fines de '
        'ubicación es el fallback por IP, que exige confirmación previa y '
        'no envía coordenadas ni identificadores. Los datos biométricos '
        'nunca se almacenan ni se transmiten.',
    codeSnippet:
        'String mask(String message, Iterable<String> secrets) {\n'
        '  var safe = message;\n'
        '  for (final secret in secrets) {\n'
        "    safe = safe.replaceAll(secret, '***');\n"
        '  }\n'
        '  return safe;\n'
        '}\n'
        '\n'
        "log(mask('Posición: \$lat,\$lon', [lat, lon]));",
    relatedDemo: ComponentId.gps,
  ),
];

/// Tema teórico asociado a una demo (Req. 17.5, 17.6).
///
/// Cada componente apunta al tema más cercano; si ninguno enlaza
/// directamente a él se usa "Buenas prácticas".
TheoryTopic topicForDemo(ComponentId id) {
  for (final topic in theoryTopics) {
    if (topic.relatedDemo == id) return topic;
  }
  return theoryTopics.firstWhere((t) => t.id == 'best_practices');
}

/// Fila de la tabla de buenas prácticas (Req. 17.7).
class BestPractice {
  const BestPractice(this.name, this.description);
  final String name;
  final String description;
}

/// Seis buenas prácticas; cada descripción tiene de 1 a 3 frases.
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

/// Normativa o política de privacidad y su relación con los componentes
/// (Req. 14.11).
class PrivacyItem {
  const PrivacyItem(this.name, this.summary, this.relatedComponents);
  final String name;
  final String summary;
  final String relatedComponents;
}

const List<PrivacyItem> privacySummaries = [
  PrivacyItem(
    'GDPR',
    'Reglamento europeo de protección de datos. Exige base legal, '
        'minimización y derecho de supresión para los datos personales.',
    'Relacionado con GPS, cámara, audio y biometría, que tratan datos '
        'personales.',
  ),
  PrivacyItem(
    'CCPA',
    'Ley de privacidad de California. Da derecho a saber, borrar y '
        'rechazar la venta de la información personal.',
    'Relacionado con GPS y con la opción Borrar datos de la demo.',
  ),
  PrivacyItem(
    'BIPA',
    'Ley de Illinois sobre información biométrica. Exige consentimiento '
        'por escrito y prohíbe conservarla sin necesidad.',
    'Relacionado con la demo de biometría, que no almacena ni transmite '
        'datos biométricos.',
  ),
  PrivacyItem(
    'COPPA',
    'Ley estadounidense de protección de la privacidad de menores de 13 '
        'años. Limita la recolección de datos sin consentimiento parental.',
    'Relacionado con cámara, audio y ubicación, y con la ausencia de '
        'analítica y publicidad.',
  ),
  PrivacyItem(
    'Data Safety de Google Play',
    'Formulario donde se declaran los datos que recoge y comparte la app '
        'en Google Play.',
    'Aplica a ubicación, fotos, video y audio; esta app declara que no '
        'comparte datos con terceros.',
  ),
  PrivacyItem(
    'App Privacy Details de Apple',
    'Etiquetas de privacidad de la App Store que describen los datos '
        'recogidos y su finalidad.',
    'Aplica a ubicación, cámara, micrófono y Face ID, con textos de uso '
        'en cada permiso.',
  ),
];
