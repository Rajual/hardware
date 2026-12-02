import 'package:hardware/core/foundation/hardware_failure.dart';

abstract interface class FibonacciService {
  /// `n` en [0, 90]; el resultado cabe en `int` de 64 bits.
  Future<Result<int>> compute(int n);
}
