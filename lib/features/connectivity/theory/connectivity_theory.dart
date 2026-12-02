import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic connectivityTheoryTopic = TheoryTopic(
  id: 'connectivity',
  title: 'Conectividad y Red',
  summary:
      'La monitorización de conectividad identifica en tiempo real las '
      'interfaces de red activas del sistema, como Wi-Fi, datos móviles, '
      'Ethernet o túneles VPN. Consultar el nombre de la red inalámbrica '
      '(SSID) y la dirección IP local exige permisos de ubicación en '
      'plataformas móviles modernas y requiere enmascarar los identificadores '
      'en cualquier registro para proteger la privacidad del usuario.',
  codeSnippet:
      'Connectivity().onConnectivityChanged.listen((results) {\n'
      '  final kinds = mapConnectivity(results);\n'
      '  log(kinds.map((k) => k.name).join(", "));\n'
      '});',
  relatedDemo: ComponentId.connectivity,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'connectivity_plus: ^7.3.1, network_info_plus: ^7.0.0',
    androidConfig: 'AndroidManifest.xml: INTERNET, ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE (+ ubicación para SSID).',
    iosConfig: 'Info.plist: NSLocationWhenInUseUsageDescription y Podfile PERMISSION_LOCATION_WHENINUSE=1 para SSID.',
    desktopOrWebNotes: 'macOS: com.apple.security.network.client en entitlements.',
    keyFiles: [
      'lib/features/connectivity/data/real_network_service.dart',
      'lib/features/connectivity/platform/android/AndroidManifest.fragment.xml',
      'lib/features/connectivity/README.md',
    ],
  ),
);

const CodeInsight connectivityCodeInsight = CodeInsight(
  id: 'connectivity',
  sourcePath: 'lib/features/connectivity/data/real_network_service.dart',
  snippet: r'''
  @override
  Future<Result<NetworkInfo>> current() => guard(() async {
    final results = await _check();
    return _build(results);
  });''',
  summaryLabel: 'Código que consulta el estado actual de conectividad y construye NetworkInfo',
  relatedDemo: ComponentId.connectivity,
);
