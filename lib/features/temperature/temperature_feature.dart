import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/platform/availability.dart';

import 'data/real_temperature_service.dart';
import 'domain/temperature_service.dart';
import 'presentation/bloc/temperature_cubit.dart';
import 'presentation/view/temperature_view.dart';
import 'theory/temperature_theory.dart';

const temperatureFeature = FeatureManifest(
  id: ComponentId.temperature,
  featureId: 'temperature',
  card: FeatureCard(
    title: 'Temperatura',
    subtitle: 'Termómetro y estado térmico vía FFI + MethodChannel',
    icon: Icons.thermostat,
    category: 'Sensores',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.macos: Availability.available,
    AppPlatform.linux: Availability.available,
    AppPlatform.windows: Availability.available,
    AppPlatform.web: Availability.available,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [temperatureTheory],
  codeInsights: [temperatureCodeInsight],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<TemperatureService>(RealTemperatureService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) => TemperatureView(
  createCubit: () => TemperatureCubit(service: locator<TemperatureService>()),
  onOpenTheory: () => unawaited(context.push(theoryPath('temperature'))),
  onBack: () => context.pop(),
);
