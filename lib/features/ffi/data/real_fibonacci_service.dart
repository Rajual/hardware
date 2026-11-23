import 'dart:isolate';

import 'package:fpdart/fpdart.dart';

import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/validators.dart' show kFibMaxInput;
import '../domain/fibonacci_result.dart';
import '../domain/fibonacci_service.dart';
import 'fibonacci_dart.dart';
import 'fibonacci_native.dart';

/// Función top-level ejecutada dentro de `Isolate.run`.
///
/// No captura ningún `DynamicLibrary` ni closure del hilo principal: el
/// Isolate trabajador abre `libfibonacci` localmente mediante `loadNativeFib()`,
/// evitando `Illegal argument in isolate message: (object is a DynamicLibrary)`.
Result<FibonacciResult> _computeTimedInWorker(int n) =>
    RealFibonacciService().computeTimedSync(n);

/// Fibonacci vía `dart:ffi` con comparación contra Dart (Req. 11.6, 2.6).
///
/// Si la biblioteca nativa no se puede cargar (o en Web), el resultado de
/// Dart sigue siendo real: solo se indica que no hubo medición nativa que
/// comparar (Req. 11.8).
class RealFibonacciService implements FibonacciService {
  RealFibonacciService({int Function(int)? nativeFib})
    : _hasCustomNative = nativeFib != null,
      _native = nativeFib ?? loadNativeFib();

  final bool _hasCustomNative;
  final int Function(int)? _native;

  /// Verdadero si la función C está disponible.
  bool get nativeAvailable => _native != null;

  @override
  Future<Result<int>> compute(int n) async =>
      (await computeTimed(n)).map((r) => r.value);

  /// Calcula síncronamente con ambas implementaciones y mide cada una en µs.
  Result<FibonacciResult> computeTimedSync(int n) {
    if (n < 0 || n > kFibMaxInput) {
      return left(const UnknownFailure('El valor debe estar entre 0 y 90.'));
    }
    try {
      final dartWatch = Stopwatch()..start();
      final dartValue = fibDart(n);
      dartWatch.stop();

      final native = _native;
      if (native == null) {
        return right(
          FibonacciResult(
            value: dartValue,
            dartMicros: dartWatch.elapsedMicroseconds,
            onlyDart: true,
          ),
        );
      }
      final nativeWatch = Stopwatch()..start();
      final nativeValue = native(n);
      nativeWatch.stop();
      return right(
        FibonacciResult(
          value: nativeValue,
          dartMicros: dartWatch.elapsedMicroseconds,
          nativeMicros: nativeWatch.elapsedMicroseconds,
          onlyDart: false,
        ),
      );
    } catch (e) {
      return left(UnknownFailure('Error al calcular Fibonacci: $e'));
    }
  }

  /// Calcula con ambas implementaciones en el hilo actual y mide cada una en µs.
  Future<Result<FibonacciResult>> computeTimed(int n) async =>
      computeTimedSync(n);

  /// Ejecuta el cálculo en un Isolate de fondo (`Isolate.run`), abriendo
  /// `DynamicLibrary` dentro del propio Isolate trabajador.
  Future<Result<FibonacciResult>> computeTimedInIsolate(int n) async {
    if (_hasCustomNative) {
      return computeTimedSync(n);
    }
    try {
      return await Isolate.run(() => _computeTimedInWorker(n));
    } on UnsupportedError {
      // Web no soporta Isolate.run: degrada limpiamente al hilo actual.
      return computeTimedSync(n);
    } catch (e) {
      return left(UnknownFailure('Error al ejecutar FFI en Isolate: $e'));
    }
  }
}
