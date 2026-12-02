import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic batteryTheoryTopic = TheoryTopic(
  id: 'battery',
  title: 'Batería y consumo',
  summary:
      'La lectura del nivel de batería y el estado de carga permite a las apps '
      'adaptar su comportamiento ante situaciones de bajo consumo o ahorro '
      'de energía. En Flutter, battery_plus expone el porcentaje de 0 a 100 y '
      'el estado (cargando, descargando, llena). Debido a que algunas plataformas '
      'no emiten eventos por cada punto porcentual, es común complementar '
      'el listener con un sondeo periódico de baja frecuencia.',
  codeSnippet:
      'final battery = Battery();\n'
      'final level = await battery.batteryLevel;\n'
      'battery.onBatteryStateChanged.listen((state) {\n'
      "  print('Estado: \$state');\n"
      '});',
  relatedDemo: ComponentId.battery,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'battery_plus: ^7.1.2',
    androidConfig: 'No requiere permisos en AndroidManifest.xml.',
    iosConfig: 'No requiere claves en Info.plist.',
    desktopOrWebNotes: 'Soportado en macOS, Windows y Linux.',
    keyFiles: [
      'lib/features/battery/data/real_battery_service.dart',
      'lib/features/battery/README.md',
    ],
  ),
);

const TheoryTopic crossPlatformTheoryTopic = TheoryTopic(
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
);

const CodeInsight batteryCodeInsight = CodeInsight(
  id: 'battery',
  sourcePath: 'lib/features/battery/data/real_battery_service.dart',
  snippet: r'''
  Future<BatteryStatus> _read() async {
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;
    return BatteryStatus(
      level: normalizeBattery(level),
      state: mapBatteryState(state),
    );
  }''',
  summaryLabel: 'Código que lee el nivel porcentual y el estado de carga de la batería',
  relatedDemo: ComponentId.battery,
);
