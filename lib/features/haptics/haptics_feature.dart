import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_haptics_service.dart';
import 'domain/haptics_service.dart';
import 'presentation/bloc/haptics_cubit.dart';
import 'presentation/view/haptics_view.dart';
import 'theory/haptics_theory.dart';

export 'data/real_haptics_service.dart';
export 'domain/haptics_service.dart';
export 'presentation/bloc/haptics_cubit.dart';
export 'presentation/view/haptics_view.dart';
export 'theory/haptics_theory.dart';

const hapticsFeature = FeatureManifest(
  id: ComponentId.haptics,
  featureId: 'haptics',
  card: FeatureCard(
    title: 'Háptica',
    subtitle: 'Vibración y respuestas del sistema',
    icon: Icons.vibration,
    category: 'Sistema',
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
  theoryTopics: [hapticsTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<HapticsService>(RealHapticsService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return BlocProvider<HapticsCubit>(
    create: (_) => HapticsCubit(service: locator<HapticsService>())..init(),
    child: HapticsView(
      onOpenTheory: () => unawaited(context.push(theoryPath('haptics'))),
    ),
  );
}
