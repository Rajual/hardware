import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_battery_service.dart';
import 'domain/battery_service.dart';
import 'presentation/view/battery_view.dart';
import 'theory/battery_theory.dart';

export 'data/real_battery_service.dart';
export 'domain/battery_service.dart';
export 'presentation/bloc/battery_bloc.dart';
export 'presentation/view/battery_view.dart';
export 'theory/battery_theory.dart';

const batteryFeature = FeatureManifest(
  id: ComponentId.battery,
  featureId: 'battery',
  card: FeatureCard(
    title: 'Batería',
    subtitle: 'Nivel y estado de carga',
    icon: Icons.battery_full,
    category: 'Sistema',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.unsupported,
    AppPlatform.macos: Availability.available,
    AppPlatform.windows: Availability.available,
    AppPlatform.linux: Availability.available,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [batteryTheoryTopic, crossPlatformTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<BatteryService>(RealBatteryService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return BatteryDemoPage(
    service: locator<BatteryService>(),
    onOpenTheory: () => unawaited(context.push(theoryPath('battery'))),
  );
}
