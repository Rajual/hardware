import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Error lanzado cuando una prueba intenta acceder a la red.
class NetworkAccessError extends Error {
  NetworkAccessError(this.detail);
  final String detail;
  @override
  String toString() => 'NetworkAccessError: acceso a red no permitido ($detail)';
}

/// `HttpOverrides` que falla ante cualquier intento de crear un cliente HTTP.
class FailingHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw NetworkAccessError('createHttpClient');
}

/// Error lanzado cuando se invoca un canal sin manejador registrado.
class UnhandledChannelError extends Error {
  UnhandledChannelError(this.channel, this.method);
  final String channel;
  final String method;
  @override
  String toString() =>
      'UnhandledChannelError: canal "$channel" sin manejador (método $method)';
}

/// Registro de llamadas a canales de método durante una prueba.
class ChannelCallLog {
  final List<({String channel, String method})> calls = [];

  int count(String channel, [String? method]) => calls
      .where((c) => c.channel == channel && (method == null || c.method == method))
      .length;
}

/// Canales de plataforma que una prueba de aislamiento vigila.
///
/// Cada canal vigilado registra la llamada y, si no se aportó un manejador,
/// falla (lanza [UnhandledChannelError]) en lugar de devolver `null` en
/// silencio.
class StrictChannelGuard {
  StrictChannelGuard(this.channels, {Map<String, MethodCallHandler>? handlers})
      : handlers = handlers ?? const {};

  final List<String> channels;
  final Map<String, MethodCallHandler> handlers;
  final ChannelCallLog log = ChannelCallLog();
  final List<UnhandledChannelError> violations = [];

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in channels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), (call) async {
        log.calls.add((channel: name, method: call.method));
        final handler = handlers[name];
        if (handler == null) {
          final error = UnhandledChannelError(name, call.method);
          violations.add(error);
          throw error;
        }
        return handler(call);
      });
    }
  }

  void uninstall() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final name in channels) {
      messenger.setMockMethodCallHandler(MethodChannel(name), null);
    }
  }
}

typedef MethodCallHandler = Future<Object?>? Function(MethodCall call);

/// Instala el aislamiento total: sin red y con canales vigilados.
///
/// Devuelve el guardián para consultar llamadas. Registra la limpieza con
/// `addTearDown`.
StrictChannelGuard installIsolation(
  List<String> channels, {
  Map<String, MethodCallHandler>? handlers,
}) {
  final previous = HttpOverrides.current;
  HttpOverrides.global = FailingHttpOverrides();
  final guard = StrictChannelGuard(channels, handlers: handlers)..install();
  addTearDown(() {
    guard.uninstall();
    HttpOverrides.global = previous;
  });
  return guard;
}
