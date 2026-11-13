import 'package:equatable/equatable.dart';

/// Resultado de la demo FFI con tiempos en microsegundos (Req. 11.6, 11.8).
class FibonacciResult extends Equatable {
  const FibonacciResult({
    required this.value,
    required this.dartMicros,
    this.nativeMicros,
    required this.onlyDart,
  });

  final int value;

  /// Tiempo de la implementación Dart, en µs.
  final int dartMicros;

  /// Tiempo de la función C en µs; `null` si no hay biblioteca nativa.
  final int? nativeMicros;

  /// Verdadero cuando la biblioteca nativa (`dart:ffi`) no se pudo cargar y
  /// solo se calculó y midió la implementación Dart. El valor es real (no
  /// simulado); simplemente no hubo comparación con la parte nativa.
  final bool onlyDart;

  @override
  List<Object?> get props => [value, dartMicros, nativeMicros, onlyDart];
}
