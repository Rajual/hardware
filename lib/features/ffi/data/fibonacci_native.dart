// Importación condicional: dart:ffi solo existe donde hay dart:io (no Web).
export 'fibonacci_native_stub.dart'
    if (dart.library.io) '../platform/native/fibonacci_native_io.dart';
