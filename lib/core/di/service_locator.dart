import 'package:get_it/get_it.dart';

import '../../domain/entities/availability.dart';
import '../../domain/entities/component_id.dart';
import '../lifecycle/lifecycle_coordinator.dart';
import '../platform/platform_selector.dart';
import '../theme/app_theme.dart';
import 'global_error_handler.dart';
import 'hardware_registry.dart';

export 'global_error_handler.dart';
export 'hardware_registry.dart';

/// Localizador global de servicios.
final GetIt serviceLocator = GetIt.instance;

/// Configura la inyección de dependencias (Req. 15.3, 15.4, 15.6, 15.9, 15.10).
///
/// - Registra [HardwareRegistry] con una implementación por servicio.
/// - Registra [LifecycleCoordinator] y [HighContrastController] como
///   singletons que sobreviven al re-registro en caliente.
/// - Instala el manejo global de errores con `SecureLogger` (Req. 13.9).
///
/// No solicita ningún permiso ni accede a hardware durante el arranque.
/// Es idempotente: si ya está configurado, solo actualiza el registro.
HardwareRegistry setupServiceLocator({
  GetIt? locator,
  AppPlatform? platform,
  Map<ComponentId, Availability>? availability,
  bool installErrorHandlers = true,
  bool attachLifecycle = true,
}) {
  final getIt = locator ?? serviceLocator;

  if (getIt.isRegistered<HardwareRegistry>()) {
    final existing = getIt<HardwareRegistry>();
    existing.register(availability: availability);
    return existing;
  }

  final registry = HardwareRegistry(
    locator: getIt,
    platform: platform,
    availability: availability,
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
