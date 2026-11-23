import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic ffiTheoryTopic = TheoryTopic(
  id: 'ffi',
  title: 'FFI',
  summary:
      'La interfaz de funciones foráneas, dart:ffi, permite llamar '
      'directamente a funciones escritas en C sin pasar por mensajes '
      'asíncronos. Se carga la biblioteca dinámica, se busca el símbolo '
      'por su nombre y se convierte a una función de Dart con asFunction. '
      'Es útil para cálculos intensivos o para reutilizar bibliotecas '
      'existentes, porque la llamada es síncrona y con poca sobrecarga. '
      'La demo compara el tiempo de una función C que calcula Fibonacci '
      'con el de una versión en Dart. En Web dart:ffi no está disponible, '
      'por lo que solo se mide la implementación en Dart y se indica que '
      'no hubo comparación con la parte nativa.',
  codeSnippet:
      "final lib = DynamicLibrary.open('libfibonacci.so');\n"
      '\n'
      'typedef _CFib = Int64 Function(Int32 n);\n'
      'typedef _DartFib = int Function(int n);\n'
      '\n'
      'final fib = lib.lookupFunction<_CFib, _DartFib>(\n'
      "  'fibonacci',\n"
      ');\n'
      '\n'
      'final result = fib(40);',
  relatedDemo: ComponentId.ffi,
);
