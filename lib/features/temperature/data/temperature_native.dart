export 'temperature_native_stub.dart'
    if (dart.library.ffi) '../platform/native/temperature_ffi_io.dart'
    if (dart.library.js_interop) '../platform/web/temperature_web_reader.dart';
