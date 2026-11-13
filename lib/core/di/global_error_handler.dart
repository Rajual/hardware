import 'package:flutter/foundation.dart';

import '../logging/secure_logger.dart';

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
