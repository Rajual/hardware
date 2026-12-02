import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

import 'data/http_ip_location_service.dart';
import 'data/real_gps_service.dart';
import 'domain/gps_service.dart';
import 'domain/ip_location_service.dart';
import 'presentation/bloc/gps_bloc.dart';
import 'presentation/view/gps_view.dart';
import 'theory/gps_theory.dart';

export 'data/http_ip_location_service.dart';
export 'data/real_gps_service.dart';
export 'domain/geo_position.dart';
export 'domain/gps_service.dart';
export 'domain/ip_location_service.dart';
export 'presentation/bloc/gps_bloc.dart';
export 'presentation/bloc/gps_event.dart';
export 'presentation/bloc/gps_state.dart';
export 'presentation/view/gps_view.dart';
export 'theory/gps_theory.dart';

/// Manifiesto del feature de GPS.
const gpsFeature = FeatureManifest(
  id: ComponentId.gps,
  featureId: 'gps',
  card: FeatureCard(
    title: 'GPS',
    subtitle: 'Coordenadas geográficas y geolocalización',
    icon: Icons.location_on,
    category: 'Sensores',
  ),
  availability: {
    AppPlatform.android: Availability.available,
    AppPlatform.ios: Availability.available,
    AppPlatform.web: Availability.available,
    AppPlatform.macos: Availability.available,
    AppPlatform.windows: Availability.available,
    AppPlatform.linux: Availability.unsupported,
  },
  registerDependencies: _register,
  buildDemo: _buildDemo,
  theoryTopics: [gpsTheoryTopic, privacyTheoryTopic],
  codeInsights: [gpsCodeInsight],
  permissions: [
    PermissionRequirement(
      label: 'Ubicación (en uso)',
      permission: AppPermission.locationWhenInUse,
    ),
  ],
);

void _register(GetIt locator, FeatureRegistrationContext context) {
  context.addLazy<GpsService>(RealGpsService.new);
  context.addLazy<IpLocationService>(HttpIpLocationService.new);
}

Widget _buildDemo(BuildContext context, GetIt locator) {
  final coordinator = locator<LifecycleCoordinator>();
  return GpsView(
    createBloc: () => GpsBloc(
      gpsService: locator<GpsService>(),
      ipService: locator<IpLocationService>(),
    ),
    permissionGateway: locator<PermissionGateway>(),
    onOpenLocationSettings: () =>
        unawaited(locator<GpsService>().openLocationSettings()),
    onOpenTheory: () => unawaited(context.push(theoryPath('gps'))),
    coordinator: coordinator,
  );
}
