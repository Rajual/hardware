import 'dart:ffi';
import 'dart:io';

typedef _FibC = Uint64 Function(Int32);
typedef _FibDart = int Function(int);

/// Carga `fib` desde la biblioteca nativa del host.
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
      // Símbolo enlazado estáticamente en el ejecutable, si se añadió.
      lib = DynamicLibrary.process();
    } else {
      return null;
    }
    final fn = lib.lookupFunction<_FibC, _FibDart>('fib');
    return fn;
  } catch (_) {
    return null;
  }
}
