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

import 'data/real_proximity_service.dart';
import 'domain/proximity_service.dart';
import 'presentation/bloc/proximity_bloc.dart';
import 'presentation/view/proximity_view.dart';
import 'theory/proximity_theory.dart';

export 'data/real_proximity_service.dart';
export 'domain/proximity_sample.dart';
export 'domain/proximity_service.dart';
export 'presentation/bloc/proximity_bloc.dart';
export 'presentation/view/proximity_view.dart';

const proximityFeature = FeatureManifest(
  id: ComponentId.proximity,
  featureId: 'proximity',
  card: FeatureCard(
    title: 'Proximidad',
    subtitle: 'Detección binaria de objetos cercanos al dispositivo',
    icon: Icons.sensors,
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
  theoryTopics: [proximityTheory],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<ProximityService>(RealProximityService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  return BlocProvider<ProximityBloc>(
    create: (_) =>
        ProximityBloc(service: locator<ProximityService>())
          ..add(const SensorStarted()),
    child: ProximityView(
      coordinator: coordinator,
      onOpenTheory: () => unawaited(context.push(theoryPath('proximity'))),
    ),
  );
}
