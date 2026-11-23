// AUTO-GENERATED BINDINGS (ffigen) para lib/features/ffi/platform/native/fibonacci.h
import 'dart:ffi' as ffi;

typedef NativeFib = ffi.Uint64 Function(ffi.Int32 n);
typedef DartFib = int Function(int n);

/// Bindings tipados de Direct Native Interop (`ffigen`) para `libfibonacci`.
class FibonacciBindings {
  FibonacciBindings(ffi.DynamicLibrary dynamicLibrary)
    : _lookup = dynamicLibrary.lookup;

  final ffi.Pointer<T> Function<T extends ffi.NativeType>(String symbolName)
  _lookup;

  /// Calcula el n-ésimo número de Fibonacci en C (`uint64_t fib(int n)`).
  int fib(int n) => _fib(n);

  late final _fibPtr = _lookup<ffi.NativeFunction<NativeFib>>('fib');
  late final DartFib _fib = _fibPtr.asFunction<DartFib>();
}
