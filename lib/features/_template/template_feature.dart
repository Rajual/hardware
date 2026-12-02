import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/platform/availability.dart';

/// Manifiesto plantilla de ejemplo.
const templateFeature = FeatureManifest(
  id: ComponentId.accelerometer, // Reemplazar con el ComponentId respectivo
  featureId: '_template',
  card: FeatureCard(
    title: 'Template',
    subtitle: 'Módulo plantilla',
    icon: IconData(0xe000),
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.unsupported,
    AppPlatform.macos: Availability.unsupported,
    AppPlatform.windows: Availability.unsupported,
    AppPlatform.linux: Availability.unsupported,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  // context.addLazy<MiServicio>(RealMiServicio.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return const SizedBox();
}
