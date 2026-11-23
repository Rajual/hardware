import 'package:get_it/get_it.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/platform/availability.dart';

import '../platform/lifecycle_coordinator.dart';
import '../platform/platform_selector.dart';
import 'global_error_handler.dart';
import 'hardware_registry.dart';

export 'global_error_handler.dart';
export 'hardware_registry.dart';

/// Localizador global de servicios.
final GetIt serviceLocator = GetIt.instance;

/// Registrador de dependencias por defecto.
HardwareRegistrar? defaultHardwareRegistrar;

/// Configura la inyección de dependencias (Req. 15.3, 15.4, 15.6, 15.9, 15.10).
HardwareRegistry setupServiceLocator({
  GetIt? locator,
  AppPlatform? platform,
  Map<ComponentId, Availability>? availability,
  bool installErrorHandlers = true,
  bool attachLifecycle = true,
  HardwareRegistrar? registrar,
}) {
  final getIt = locator ?? serviceLocator;
  final reg = registrar ?? defaultHardwareRegistrar;

  if (getIt.isRegistered<HardwareRegistry>()) {
    final existing = getIt<HardwareRegistry>();
    existing.register(availability: availability);
    return existing;
  }

  final registry = HardwareRegistry(
    locator: getIt,
    platform: platform,
    availability: availability,
    registrar: reg,
  )..register();
  getIt.registerSingleton<HardwareRegistry>(registry);

  getIt.registerLazySingleton<LifecycleCoordinator>(
    () => LifecycleCoordinator(attach: attachLifecycle),
    dispose: (c) => c.dispose(),
  );
  getIt.registerLazySingleton<HighContrastController>(
    HighContrastController.new,
    dispose: (c) => c.dispose(),
  );

  if (installErrorHandlers) installGlobalErrorHandlers();
  return registry;
}

/// Elimina todos los registros (para pruebas o cierre de la aplicación).
Future<void> resetServiceLocator({GetIt? locator}) async {
  final getIt = locator ?? serviceLocator;
  if (getIt.isRegistered<HardwareRegistry>()) {
    await getIt<HardwareRegistry>().dispose();
  }
  await getIt.reset();
}
