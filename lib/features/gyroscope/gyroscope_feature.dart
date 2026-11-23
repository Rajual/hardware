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

import 'data/real_gyroscope_service.dart';
import 'presentation/bloc/gyroscope_bloc.dart';
import 'presentation/view/gyroscope_view.dart';
import 'theory/gyroscope_theory.dart';

export 'data/real_gyroscope_service.dart';
export 'domain/gyroscope_service.dart';
export 'presentation/bloc/gyroscope_bloc.dart';
export 'presentation/view/gyroscope_view.dart';

const gyroscopeFeature = FeatureManifest(
  id: ComponentId.gyroscope,
  featureId: 'gyroscope',
  card: FeatureCard(
    title: 'Giroscopio',
    subtitle: 'Velocidad angular y rotación en 3 ejes',
    icon: Icons.screen_rotation,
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
  theoryTopics: [gyroscopeTheory],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<GyroscopeService>(RealGyroscopeService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  return BlocProvider<GyroscopeBloc>(
    create: (_) =>
        GyroscopeBloc(service: locator<GyroscopeService>())
          ..add(const SensorStarted()),
    child: GyroscopeView(
      coordinator: coordinator,
      onOpenTheory: () => unawaited(context.push(theoryPath('gyroscope'))),
    ),
  );
}
