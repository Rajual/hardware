import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic bleTheoryTopic = TheoryTopic(
  id: 'ble',
  title: 'Bluetooth Low Energy',
  summary:
      'Bluetooth Low Energy (BLE) es un protocolo inalámbrico de corto alcance '
      'optimizado para un consumo mínimo de batería. Permite descubrir '
      'periféricos cercanos mediante paquetes de anuncio con indicador de '
      'intensidad de señal (RSSI en dBm) y establecer conexiones GATT con '
      'límites de tiempo estrictos, liberando siempre el escaneo y las '
      'conexiones activas al cerrar la pantalla.',
  codeSnippet:
      'FlutterBluePlus.onScanResults.listen((results) {\n'
      '  for (final r in results) {\n'
      '    log("\${r.device.remoteId}: \${r.rssi} dBm");\n'
      '  }\n'
      '});',
  relatedDemo: ComponentId.ble,
);
