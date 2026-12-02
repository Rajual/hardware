import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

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
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'flutter_blue_plus: ^2.3.15, permission_handler: 12.0.1',
    androidConfig: 'BLUETOOTH_SCAN (neverForLocation), BLUETOOTH_CONNECT, BLUETOOTH/ADMIN (maxSdkVersion=30), uses-feature bluetooth_le.',
    iosConfig: 'Info.plist: NSBluetoothAlwaysUsageDescription y NSBluetoothPeripheralUsageDescription. Podfile: PERMISSION_BLUETOOTH=1.',
    desktopOrWebNotes: 'macOS: com.apple.security.device.bluetooth en entitlements.',
    keyFiles: [
      'lib/features/ble/data/real_ble_service.dart',
      'lib/features/ble/platform/android/AndroidManifest.fragment.xml',
      'lib/features/ble/README.md',
    ],
  ),
);

const CodeInsight bleCodeInsight = CodeInsight(
  id: 'ble',
  sourcePath: 'lib/features/ble/data/real_ble_service.dart',
  snippet: r'''
          results = FlutterBluePlus.onScanResults.listen(
            (list) {
              if (!controller.isClosed) {
                controller.add(right(list.map(_toDevice).toList()));
              }
            },''',
  summaryLabel: 'Código que escucha los resultados de escaneo BLE y los transforma a entidades BleDevice',
  relatedDemo: ComponentId.ble,
);
