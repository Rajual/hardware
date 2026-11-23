import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/infra/hardware_registry.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'presentation/view/input_peripherals_view.dart';
import 'theory/input_peripherals_theory.dart';

export 'presentation/bloc/input_peripherals_cubit.dart';
export 'presentation/view/input_peripherals_view.dart';

const inputPeripheralsFeature = FeatureManifest(
  id: ComponentId.inputPeripherals,
  featureId: 'input_peripherals',
  card: FeatureCard(
    title: 'Periféricos de entrada',
    subtitle: 'Captura de teclado de hardware, ratón y punteros',
    icon: Icons.keyboard,
    category: 'Hardware UI',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.available,
    AppPlatform.macos: Availability.available,
    AppPlatform.windows: Availability.available,
    AppPlatform.linux: Availability.available,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [inputPeripheralsTheory],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final registry = locator<HardwareRegistry>();
  return InputPeripheralsDemoPage(
    isMobile:
        registry.platform == AppPlatform.android ||
        registry.platform == AppPlatform.ios,
    onOpenTheory: () =>
        unawaited(context.push(theoryPath('input_peripherals'))),
  );
}
