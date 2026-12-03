export 'native_view_platform_stub.dart'
    if (dart.library.io) '../platform/native/native_view_platform_io.dart'
    if (dart.library.js_interop) '../platform/web/native_view_platform_web.dart';
