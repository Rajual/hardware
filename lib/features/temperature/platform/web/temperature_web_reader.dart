import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('window')
external JSObject get _window;

@JS('PressureObserver')
extension type _PressureObserver._(JSObject _) implements JSObject {
  external factory _PressureObserver(JSFunction callback);
  external JSPromise<JSAny?> observe(JSString source);
  external void disconnect();
}

/// En Web no existe `dart:ffi`.
double? readNativeTemperatureCelsius() => null;

int? readAndroidThermalStatusFfi() => null;

/// Lee el estado térmico/presión CPU vía W3C Compute Pressure API si está disponible.
Future<String?> readWebThermalState() async {
  if (!_window.has('PressureObserver')) return null;

  final completer = Completer<String?>();
  _PressureObserver? observer;
  try {
    final cb = ((JSArray<JSObject> records) {
      if (completer.isCompleted) return;
      if (records.length > 0) {
        final first = records[0];
        final state = first.getProperty<JSString?>('state'.toJS)?.toDart;
        completer.complete(state);
      } else {
        completer.complete(null);
      }
    }).toJS;

    observer = _PressureObserver(cb);
    await observer.observe('cpu'.toJS).toDart.timeout(
      const Duration(milliseconds: 1200),
    );
    return await completer.future.timeout(
      const Duration(milliseconds: 1200),
      onTimeout: () => null,
    );
  } catch (_) {
    return null;
  } finally {
    try {
      observer?.disconnect();
    } catch (_) {}
  }
}
