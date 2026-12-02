import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/hardware_registry.dart';
import 'package:hardware/core/foundation/secure_logger.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

export 'package:hardware/core/foundation/hardware_registry.dart';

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

/// Destino de los mensajes ya enmascarados (sustituible en pruebas).
typedef ErrorLogSink = void Function(String maskedMessage);

/// Instala el manejo global de errores (Req. 13.9, 15.7).
///
/// - `FlutterError.onError` y `PlatformDispatcher.onError` registran el error
///   con [SecureLogger] (enmascarando IP, coordenadas, SSID y MAC) y evitan
///   que la excepción termine la aplicación.
/// - Devuelve una función que restaura los manejadores previos.
VoidCallback installGlobalErrorHandlers({
  ErrorLogSink? sink,
  PlatformDispatcher? dispatcher,
}) {
  final platform = dispatcher ?? PlatformDispatcher.instance;
  final previousFlutter = FlutterError.onError;
  final previousPlatform = platform.onError;

  void report(String origin, Object error, StackTrace? stack) {
    final message = '$origin: $error${stack == null ? '' : '\n$stack'}';
    if (sink != null) {
      sink(SecureLogger.mask(message, const []));
    } else {
      SecureLogger.log(message, name: 'error');
    }
  }

  FlutterError.onError = (details) {
    report('FlutterError', details.exception, details.stack);
  };
  platform.onError = (error, stack) {
    report('PlatformDispatcher', error, stack);
    return true;
  };

  return () {
    FlutterError.onError = previousFlutter;
    platform.onError = previousPlatform;
  };
}
