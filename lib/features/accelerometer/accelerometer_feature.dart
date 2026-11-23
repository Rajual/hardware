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

import 'data/real_accelerometer_service.dart';
import 'domain/accelerometer_service.dart';
import 'presentation/bloc/accelerometer_bloc.dart';
import 'presentation/view/accelerometer_view.dart';
import 'theory/accelerometer_theory.dart';

export 'data/real_accelerometer_service.dart';
export 'domain/accel_sample.dart';
export 'domain/accelerometer_service.dart';
export 'presentation/bloc/accelerometer_bloc.dart';
export 'presentation/view/accelerometer_view.dart';
export 'theory/accelerometer_theory.dart';

/// Manifiesto del feature de Acelerómetro (piloto de arquitectura modular).
const accelerometerFeature = FeatureManifest(
  id: ComponentId.accelerometer,
  featureId: 'accelerometer',
  card: FeatureCard(
    title: 'Acelerómetro',
    subtitle: 'Orientación, inclinación y gravedad',
    icon: Icons.speed,
    category: 'Sensores',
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
  theoryTopics: [accelerometerTheoryTopic, bestPracticesTheoryTopic],
  codeInsights: [accelerometerCodeInsight],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<AccelerometerService>(RealAccelerometerService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  return BlocProvider<AccelerometerBloc>(
    create: (_) => AccelerometerBloc(service: locator<AccelerometerService>())
      ..add(const AccelStarted()),
    child: AccelerometerView(
      onOpenTheory: () => unawaited(context.push(theoryPath('accelerometer'))),
      coordinator: coordinator,
    ),
  );
}
