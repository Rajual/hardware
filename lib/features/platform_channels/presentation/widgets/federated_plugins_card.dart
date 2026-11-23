import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/design_system.dart';

/// Plugin federado del proyecto con sus paquetes de plataforma (Req. 11.12).
class FederatedPlugin {
  const FederatedPlugin(this.name, this.platformPackages);
  final String name;
  final List<String> platformPackages;
}

const List<FederatedPlugin> kFederatedPlugins = [
  FederatedPlugin('geolocator', [
    'geolocator_platform_interface',
    'geolocator_android',
    'geolocator_apple',
    'geolocator_web',
  ]),
  FederatedPlugin('connectivity_plus', [
    'connectivity_plus_platform_interface',
    'implementaciones por plataforma incluidas en el paquete',
  ]),
];

abstract final class FederatedPluginsStrings {
  static const String title = 'Plugins federados del proyecto';
  static const String intro =
      'Cada plugin se compone de una interfaz de plataforma y una '
      'implementación por plataforma.';
}

class FederatedPluginsCard extends StatelessWidget {
  const FederatedPluginsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          key: const Key('federated_plugins_card'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  FederatedPluginsStrings.title,
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                const Text(
                  FederatedPluginsStrings.intro,
                  style: TextStyle(fontSize: kMinFontSize),
                ),
                for (final p in kFederatedPlugins) ...[
                  const SizedBox(height: 8),
                  Text(
                    p.name,
                    style: const TextStyle(
                      fontSize: kMinFontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  for (final pkg in p.platformPackages)
                    Text(
                      '• $pkg',
                      style: const TextStyle(fontSize: kMinFontSize),
                    ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const DsTelemetryPanel(
          title: 'Evolución Native Interop (MethodChannel → Pigeon → ffigen/jnigen)',
          children: [
            DsKeyValueRow(
              icon: Icons.swap_horiz,
              label: '1. MethodChannel clásico',
              value: 'Asíncrono · Serialización binaria · Strings en runtime',
              liveRegion: false,
            ),
            DsKeyValueRow(
              icon: Icons.verified_outlined,
              label: '2. Pigeon (usado en esta demo)',
              value: 'Asíncrono · Tipado en compilación (DeviceInfoApi.g.dart)',
              liveRegion: false,
            ),
            DsKeyValueRow(
              icon: Icons.bolt,
              label: '3. Direct Interop (ffigen / jnigen)',
              value: 'Síncrono FFI/JNI · Cero serialización · Requiere .release() e Isolate.run',
              liveRegion: false,
            ),
          ],
        ),
      ],
    );
  }
}
