import 'dart:ffi';
import 'dart:io';

typedef _ReadTempNative = Double Function();
typedef _ReadTempDart = double Function();

typedef _ReadThermalStatusNative = Int32 Function();
typedef _ReadThermalStatusDart = int Function();

DynamicLibrary? _openTemperatureLib() {
  if (Platform.isAndroid || Platform.isLinux) {
    return DynamicLibrary.open('libtemperature.so');
  }
  if (Platform.isWindows) {
    return DynamicLibrary.open('temperature.dll');
  }
  return null;
}

/// Carga `read_device_temperature_celsius` vía `dart:ffi` en Android, Linux y Windows.
double? readNativeTemperatureCelsius() {
  try {
    final lib = _openTemperatureLib();
    if (lib == null) return null;
    final fn = lib.lookupFunction<_ReadTempNative, _ReadTempDart>(
      'read_device_temperature_celsius',
    );
    final value = fn();
    return value > -50 ? value : null;
  } catch (_) {
    return null;
  }
}

/// Respaldo Android NDK (`AThermalManager`) vía `dart:ffi` si SELinux bloquea sysfs.
int? readAndroidThermalStatusFfi() {
  if (!Platform.isAndroid) return null;
  try {
    final lib = _openTemperatureLib();
    if (lib == null) return null;
    final fn = lib.lookupFunction<_ReadThermalStatusNative, _ReadThermalStatusDart>(
      'read_android_thermal_status_ndk',
    );
    final status = fn();
    return status >= 0 ? status : null;
  } catch (_) {
    return null;
  }
}

/// En plataformas IO no aplica la API Web de presión térmica.
Future<String?> readWebThermalState() async => null;
