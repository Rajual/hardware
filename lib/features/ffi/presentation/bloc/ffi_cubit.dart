import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/validators.dart';

import '../../domain/fibonacci_result.dart';

/// Cálculo cronometrado (p. ej. `RealFibonacciService.computeTimed`).
typedef TimedFibonacci = Future<Result<FibonacciResult>> Function(int n);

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

/// Cubit de la demo FFI (Req. 11.6-11.8).
class FfiCubit extends Cubit<FfiState> {
  FfiCubit({
    required TimedFibonacci compute,
    TimedFibonacci? computeInIsolate,
    this.nativeAvailable = true,
  }) : _compute = compute,
       _computeInIsolate = computeInIsolate ?? compute,
       super(const FfiState());

  final TimedFibonacci _compute;
  final TimedFibonacci _computeInIsolate;

  /// Si es falso, no hay biblioteca nativa que medir desde el inicio.
  final bool nativeAvailable;

  /// Alterna entre llamada FFI síncrona en el hilo actual y descarga a
  /// un `Isolate` de fondo (`Isolate.run`).
  void setIsolateMode({required bool useIsolate}) {
    emit(
      FfiState(
        result: state.result,
        error: state.error,
        running: state.running,
        useIsolate: useIsolate,
      ),
    );
  }

  /// Valida [input]; si es inválido no invoca ninguna implementación.
  Future<void> run(String input) async {
    final parsed = validateFibInput(input);
    final n = parsed.match<int?>((_) => null, (v) => v);
    if (n == null) {
      emit(
        FfiState(
          result: state.result,
          error: parsed.match((f) => f.message, (_) => ''),
          useIsolate: state.useIsolate,
        ),
      );
      return;
    }
    emit(
      FfiState(
        result: state.result,
        running: true,
        useIsolate: state.useIsolate,
      ),
    );
    final res = state.useIsolate
        ? await _computeInIsolate(n)
        : await _compute(n);
    if (isClosed) return;
    res.match(
      (f) => emit(
        FfiState(
          result: state.result,
          error: f.message,
          useIsolate: state.useIsolate,
        ),
      ),
      (r) => emit(FfiState(result: r, useIsolate: state.useIsolate)),
    );
  }
}
