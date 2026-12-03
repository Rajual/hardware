import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:hardware/app/theory_page.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/hardware_registry.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/default_hardware_probe.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
import 'package:hardware/features/home/presentation/bloc/home_bloc.dart';
import 'package:hardware/features/home/presentation/home_page.dart';
import 'package:hardware/features/permissions_debug/presentation/bloc/permissions_debug_cubit.dart';
import 'package:hardware/features/permissions_debug/presentation/permissions_debug_page.dart';

import 'features_catalog.dart';

const String homePath = '/';
const String permissionsPath = '/permissions';

/// Crea el enrutador con la pantalla de inicio, una ruta por demo, la teoría
/// y la depuración de permisos.
GoRouter buildRouter(GetIt locator) {
  return GoRouter(
    routes: [
      GoRoute(
        path: homePath,
        builder: (context, state) => BlocProvider<HomeBloc>(
          create: (_) {
            final registry = locator<HardwareRegistry>();
            return HomeBloc(
              platform: registry.platform,
              permissions: locator<PermissionGateway>(),
              deviceProbe: locator.isRegistered<DeviceHardwareProbe>()
                  ? locator<DeviceHardwareProbe>()
                  : createDefaultDeviceProbe(),
              detailProbes: buildCatalogDetailProbes(locator),
              availabilityMatrix: catalogAvailabilityMatrix,
              featurePermissions: catalogHomePermissions,
              onAvailabilityResolved: (map) =>
                  locator<HardwareRegistry>().updateAvailability(map),
            )..add(const HomeStarted());
          },
          child: HomePage(
            contrast: locator<HighContrastController>(),
            onOpenDemo: (id) => context.push<void>(demoPath(id)),
            onOpenTheory: () => unawaited(context.push<void>(theoryPath())),
            onOpenPermissions: () =>
                unawaited(context.push<void>(permissionsPath)),
          ),
        ),
      ),
      for (final manifest in featuresCatalog)
        GoRoute(
          path: demoPath(manifest.id),
          builder: (context, state) => manifest.buildDemo(context, locator),
        ),
      GoRoute(
        path: '/theory',
        builder: (context, state) {
          final registry = locator<HardwareRegistry>();
          return TheoryPage(
            topics: catalogTheoryTopics,
            availability: <ComponentId, Availability>{
              for (final id in ComponentId.values)
                id: registry.availabilityOf(id),
            },
            initialTopicId: state.uri.queryParameters['topic'],
            onOpenDemo: (id) => unawaited(context.push<void>(demoPath(id))),
          );
        },
      ),
      GoRoute(
        path: permissionsPath,
        builder: (context, state) => PermissionsDebugPage(
          gateway: locator<PermissionGateway>(),
          deleters: [
            for (final m in featuresCatalog)
              if (m.dataDeleter != null)
                DemoDataDeleter(
                  name: m.card.title,
                  delete: () => m.dataDeleter!(locator),
                ),
          ],
        ),
      ),
    ],
  );
}
