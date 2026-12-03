import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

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
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'ffi: ^2.2.0 + ffigen: ^20.1.1 (dev_dependency, ffigen.yaml)',
    androidConfig: 'android/app/build.gradle.kts: externalNativeBuild.cmake apuntando a lib/features/ffi/platform/native/CMakeLists.txt.',
    iosConfig: 'Enlace C en runner Xcode / DynamicLibrary.process().',
    desktopOrWebNotes: 'linux/CMakeLists.txt y windows/CMakeLists.txt apuntan a lib/features/ffi/platform/native.',
    keyFiles: [
      'lib/features/ffi/data/fibonacci_bindings.g.dart',
      'lib/features/ffi/platform/native/fibonacci.c',
      'ffigen.yaml',
      'lib/features/ffi/README.md',
    ],
  ),
);

const TheoryTopic directNativeInteropTheoryTopic = TheoryTopic(
  id: 'direct_native_interop',
  title: 'Direct Native Interop (ffigen y jnigen)',
  summary:
      'La interoperabilidad nativa directa elimina la serialización y la '
      'asincronía forzada de MethodChannel permitiendo que Dart invoque '
      'APIs de C, Objective-C y Swift mediante ffigen, o clases de Java '
      'y Kotlin en Android mediante jnigen sobre JNI. Las llamadas son '
      'síncronas y verificadas en tiempo de compilación. En producción '
      'deben respetarse tres reglas fundamentales: liberar referencias '
      'nativas y globales de JNI con release o Arena para evitar fugas de '
      'memoria, ejecutar cálculos pesados dentro de Isolate.run para no '
      'bloquear fotogramas del hilo de interfaz, y proteger las clases '
      'nativas frente a la ofuscación de R8 o ProGuard con anotaciones Keep.',
  codeSnippet:
      '// 1. Binding tipado generado por ffigen desde fibonacci.h\n'
      'final bindings = FibonacciBindings(DynamicLibrary.open(\'libfibonacci.so\'));\n'
      '\n'
      '// 2. Descarga a Isolate.run para no bloquear el hilo UI\n'
      'final value = await Isolate.run(() => bindings.fib(45));\n'
      '\n'
      '// 3. En jnigen (Android JNI), liberar referencias globales:\n'
      '// final build = JObject.fromRef(ref);\n'
      '// try { ... } finally { build.release(); }',
  relatedDemo: ComponentId.ffi,
);

const CodeInsight ffiCodeInsight = CodeInsight(
  id: 'ffi',
  sourcePath: 'lib/features/ffi/platform/native/fibonacci_native_io.dart',
  snippet: r'''
    final bindings = FibonacciBindings(lib);
    // Verifica que el símbolo exista al inicializar los bindings.
    bindings.fib(0);
    return bindings.fib;''',
  summaryLabel: 'Código que inicializa los bindings tipados de ffigen sobre la biblioteca C nativa libfibonacci',
  relatedDemo: ComponentId.ffi,
);
