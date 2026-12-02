import 'package:equatable/equatable.dart';

import '../../domain/fibonacci_result.dart';

class FfiState extends Equatable {
  const FfiState({
    this.result,
    this.error,
    this.running = false,
    this.useIsolate = false,
  });

  final FibonacciResult? result;
  final String? error;
  final bool running;

  /// Cuando es `true`, ejecuta la llamada FFI dentro de `Isolate.run` para
  /// evitar bloquear el hilo de interfaz (buena práctica de Direct Native Interop).
  final bool useIsolate;

  /// Verdadero cuando no hubo medición nativa que comparar (Req. 11.8).
  bool get onlyDart => result?.onlyDart ?? false;

  @override
  List<Object?> get props => [result, error, running, useIsolate];
}
