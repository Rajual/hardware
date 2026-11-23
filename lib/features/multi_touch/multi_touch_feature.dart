import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'presentation/view/multitouch_view.dart';
import 'theory/multi_touch_theory.dart';

export 'domain/pointer_rules.dart';
export 'domain/pointer_state.dart';
export 'presentation/bloc/multitouch_cubit.dart';
export 'presentation/bloc/refresh_rate_cubit.dart';
export 'presentation/view/multitouch_view.dart';

const multiTouchFeature = FeatureManifest(
  id: ComponentId.multiTouch,
  featureId: 'multi_touch',
  card: FeatureCard(
    title: 'Multi-touch y refresco',
    subtitle: 'Reconocimiento de gestos táctiles y tasa de refresco',
    icon: Icons.touch_app,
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
  theoryTopics: [multiTouchTheory],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return MultiTouchView(
    onOpenTheory: () => unawaited(context.push(theoryPath('multi_touch'))),
  );
}
