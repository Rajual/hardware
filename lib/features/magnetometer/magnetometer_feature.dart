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

import 'data/real_magnetometer_service.dart';
import 'presentation/bloc/magnetometer_bloc.dart';
import 'presentation/view/magnetometer_view.dart';
import 'theory/magnetometer_theory.dart';

export 'data/real_magnetometer_service.dart';
export 'domain/magnetometer_service.dart';
export 'presentation/bloc/magnetometer_bloc.dart';
export 'presentation/view/magnetometer_view.dart';

const magnetometerFeature = FeatureManifest(
  id: ComponentId.magnetometer,
  featureId: 'magnetometer',
  card: FeatureCard(
    title: 'Magnetómetro',
    subtitle: 'Campo magnético ambiental y brújula',
    icon: Icons.explore,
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
  theoryTopics: [magnetometerTheory],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<MagnetometerService>(RealMagnetometerService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  return BlocProvider<MagnetometerBloc>(
    create: (_) =>
        MagnetometerBloc(service: locator<MagnetometerService>())
          ..add(const SensorStarted()),
    child: MagnetometerView(
      coordinator: coordinator,
      onOpenTheory: () => unawaited(context.push(theoryPath('magnetometer'))),
    ),
  );
}
