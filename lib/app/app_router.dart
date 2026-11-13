import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/di/hardware_registry.dart';
import '../core/theme/app_theme.dart';
import '../domain/entities/availability.dart';
import '../domain/entities/component_id.dart';
import '../domain/services/permission_gateway.dart';
import '../presentation/debug_permissions/permissions_debug_page.dart';
import '../presentation/home/bloc/home_bloc.dart';
import '../presentation/home/home_page.dart';
import '../presentation/theory/theory_page.dart';
import 'demo_data_deleters.dart';
import 'demo_pages.dart';

const String homePath = '/';
const String permissionsPath = '/permissions';

/// Crea el enrutador con la pantalla de inicio, una ruta por demo, la teoría
/// y la depuración de permisos (Req. 1.3, 17.1, 12.12).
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
      for (final id in ComponentId.values)
        GoRoute(
          path: demoPath(id),
          builder: (context, state) => buildDemoPage(context, id, locator),
        ),
      GoRoute(
        path: '/theory',
        builder: (context, state) {
          final registry = locator<HardwareRegistry>();
          return TheoryPage(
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
          deleters: buildDemoDataDeleters(locator),
        ),
      ),
    ],
  );
}
