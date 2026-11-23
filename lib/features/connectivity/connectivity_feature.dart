import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

import 'data/real_network_service.dart';
import 'domain/network_service.dart';
import 'presentation/bloc/network_bloc.dart';
import 'presentation/view/network_view.dart';
import 'theory/connectivity_theory.dart';

export 'data/real_network_service.dart';
export 'domain/network_service.dart';
export 'presentation/bloc/network_bloc.dart';
export 'presentation/view/network_view.dart';
export 'theory/connectivity_theory.dart';

/// Manifiesto del feature de Conectividad / Red.
const connectivityFeature = FeatureManifest(
  id: ComponentId.connectivity,
  featureId: 'connectivity',
  card: FeatureCard(
    title: 'Red',
    subtitle: 'Estado de conexión, Wi-Fi e IP',
    icon: Icons.wifi,
    category: 'Conectividad',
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
  theoryTopics: [connectivityTheoryTopic],
  permissions: [],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<NetworkService>(
    () => RealNetworkService(permissions: locator<PermissionGateway>()),
  );
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  return NetworkView(
    createBloc: () => NetworkBloc(service: locator<NetworkService>()),
    onOpenTheory: () => unawaited(context.push(theoryPath('connectivity'))),
  );
}
