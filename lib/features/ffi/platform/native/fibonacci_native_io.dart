import 'dart:ffi';
import 'dart:io';

import '../../data/fibonacci_bindings.g.dart';

/// Carga `fib` desde la biblioteca nativa del host usando los bindings tipados
/// de Direct Native Interop ([FibonacciBindings] generados con `ffigen`).
///
/// Devuelve `null` si la biblioteca no está disponible (p. ej. iOS/macOS sin
/// enlazar, o pruebas en el host sin compilar), nunca lanza.
int Function(int)? loadNativeFib() {
  try {
    final DynamicLibrary lib;
    if (Platform.isAndroid || Platform.isLinux) {
      lib = DynamicLibrary.open('libfibonacci.so');
    } else if (Platform.isWindows) {
      lib = DynamicLibrary.open('fibonacci.dll');
    } else if (Platform.isIOS || Platform.isMacOS) {
      lib = DynamicLibrary.process();
    } else {
      return null;
    }
    final bindings = FibonacciBindings(lib);
    // Verifica que el símbolo exista al inicializar los bindings.
    bindings.fib(0);
    return bindings.fib;
  } catch (_) {
    return null;
  }
}
