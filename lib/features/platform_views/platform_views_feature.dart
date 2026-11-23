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

import 'presentation/bloc/platform_views_cubit.dart';
import 'presentation/view/platform_views_view.dart';
import 'theory/platform_views_theory.dart';

export 'presentation/bloc/platform_views_cubit.dart';
export 'presentation/native_view.dart';
export 'presentation/view/platform_views_view.dart';
export 'theory/platform_views_theory.dart';

const platformViewsFeature = FeatureManifest(
  id: ComponentId.platformViews,
  featureId: 'platform_views',
  card: FeatureCard(
    title: 'Platform Views',
    subtitle: 'Componentes nativos incrustados (AndroidView / UiKitView)',
    icon: Icons.view_in_ar,
    category: 'Nativo',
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
  theoryTopics: [platformViewsTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return BlocProvider<PlatformViewsCubit>(
    create: (_) => PlatformViewsCubit(),
    child: PlatformViewsView(
      onOpenTheory: () =>
          unawaited(context.push(theoryPath('platform_views'))),
    ),
  );
}
