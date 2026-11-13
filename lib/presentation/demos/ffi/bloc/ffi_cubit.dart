import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/fibonacci_result.dart';
import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/rules/validators.dart';

/// Cálculo cronometrado (p. ej. `RealFibonacciService.computeTimed`).
typedef TimedFibonacci = Future<Result<FibonacciResult>> Function(int n);

class FfiState extends Equatable {
  const FfiState({this.result, this.error, this.running = false});

  final FibonacciResult? result;
  final String? error;
  final bool running;

  /// Verdadero cuando no hubo medición nativa que comparar (Req. 11.8).
  bool get onlyDart => result?.onlyDart ?? false;

  @override
  List<Object?> get props => [result, error, running];
}

/// Cubit de la demo FFI (Req. 11.6-11.8).
class FfiCubit extends Cubit<FfiState> {
  FfiCubit({required TimedFibonacci compute, this.nativeAvailable = true})
    : _compute = compute,
      super(const FfiState());

  final TimedFibonacci _compute;

  /// Si es falso, no hay biblioteca nativa que medir desde el inicio.
  final bool nativeAvailable;

  /// Valida [input]; si es inválido no invoca ninguna implementación.
  Future<void> run(String input) async {
    final parsed = validateFibInput(input);
    final n = parsed.match<int?>((_) => null, (v) => v);
    if (n == null) {
      emit(
        FfiState(
          result: state.result,
          error: parsed.match((f) => f.message, (_) => ''),
        ),
      );
      return;
    }
    emit(FfiState(result: state.result, running: true));
    final res = await _compute(n);
    if (isClosed) return;
    res.match(
      (f) => emit(FfiState(result: state.result, error: f.message)),
      (r) => emit(FfiState(result: r)),
    );
  }
}
