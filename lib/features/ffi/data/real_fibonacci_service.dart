import 'package:fpdart/fpdart.dart';

import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/validators.dart' show kFibMaxInput;
import '../domain/fibonacci_result.dart';
import '../domain/fibonacci_service.dart';
import 'fibonacci_dart.dart';
import 'fibonacci_native.dart';

/// Fibonacci vía `dart:ffi` con comparación contra Dart (Req. 11.6, 2.6).
///
/// Si la biblioteca nativa no se puede cargar (o en Web), el resultado de
/// Dart sigue siendo real: solo se indica que no hubo medición nativa que
/// comparar (Req. 11.8).
class RealFibonacciService implements FibonacciService {
  RealFibonacciService({int Function(int)? nativeFib})
    : _native = nativeFib ?? loadNativeFib();

  final int Function(int)? _native;

  /// Verdadero si la función C está disponible.
  bool get nativeAvailable => _native != null;

  @override
  Future<Result<int>> compute(int n) async =>
      (await computeTimed(n)).map((r) => r.value);

  /// Calcula con ambas implementaciones y mide cada una en µs.
  Future<Result<FibonacciResult>> computeTimed(int n) async {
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
}
