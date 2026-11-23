import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/lifecycle_coordinator.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_light_sensor_service.dart';
import 'domain/light_sensor_service.dart';
import 'presentation/bloc/light_bloc.dart';
import 'presentation/view/light_view.dart';
import 'theory/light_theory.dart';

export 'data/real_light_sensor_service.dart';
export 'domain/light_rules.dart';
export 'domain/light_sensor_service.dart';
export 'presentation/bloc/light_bloc.dart';
export 'presentation/view/light_view.dart';

const lightSensorFeature = FeatureManifest(
  id: ComponentId.lightSensor,
  featureId: 'light_sensor',
  card: FeatureCard(
    title: 'Sensor de luz',
    subtitle: 'Medición de iluminancia ambiental en lux',
    icon: Icons.light_mode,
    category: 'Sensores',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.unsupported,
    AppPlatform.web: Availability.unsupported,
    AppPlatform.macos: Availability.unsupported,
    AppPlatform.windows: Availability.unsupported,
    AppPlatform.linux: Availability.unsupported,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [lightSensorTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<LightSensorService>(RealLightSensorService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  return BlocProvider<LightBloc>(
    create: (_) =>
        LightBloc(service: locator<LightSensorService>())
          ..add(const SensorStarted()),
    child: LightView(
      coordinator: coordinator,
      onOpenTheory: () => unawaited(context.push(theoryPath('light_sensor'))),
    ),
  );
}
