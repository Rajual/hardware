import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

/// Valor máximo admitido para Fibonacci con `uint64`/`int64` (Req. 11.6).
const int kFibMaxInput = 90;

final RegExp _digitsOnly = RegExp(r'^[0-9]+$');

/// Valida la entrada de Fibonacci: entero en [0, 90] (Req. 11.6, 11.7).
Either<HardwareFailure, int> validateFibInput(String input) {
  final text = input.trim();
  if (!_digitsOnly.hasMatch(text)) {
    return const Left(UnknownFailure('Introduce un entero entre 0 y 90.'));
  }
  final value = int.tryParse(text);
  if (value == null || value > kFibMaxInput) {
    return const Left(UnknownFailure('El valor debe estar entre 0 y 90.'));
  }
  return Right(value);
}
