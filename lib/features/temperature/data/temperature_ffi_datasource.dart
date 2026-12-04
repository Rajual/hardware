import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../domain/temperature_sample.dart';
import 'temperature_native.dart';

/// DataSource 1: Lectura directa síncrona mediante `dart:ffi` (C nativo).
///
/// Flujo de implementación:
/// 1. Abre la biblioteca compartida (`libtemperature.so` en Android/Linux o `temperature.dll` en Windows).
/// 2. Resuelve `read_device_temperature_celsius()` sin serialización.
/// 3. Si sysfs está bloqueado por SELinux en Android, consulta `read_android_thermal_status_ndk()` (`AThermalManager`).
/// 4. Clasifica la lectura al modelo de dominio y reporta la latencia en microsegundos.
class TemperatureFfiDataSource {
  TemperatureFfiDataSource({
    double? Function()? reader,
    int? Function()? androidThermalStatusReader,
  }) : _reader = reader ?? readNativeTemperatureCelsius,
       _androidNdkReader =
           androidThermalStatusReader ?? readAndroidThermalStatusFfi;

  final double? Function() _reader;
  final int? Function() _androidNdkReader;

  Future<Result<TemperatureSample>> read() async {
    final sw = Stopwatch()..start();
    final celsius = _reader();
    if (celsius != null && celsius.isFinite && celsius > -50) {
      sw.stop();
      return right(
        TemperatureSample(
          celsius: celsius,
          thermalState: classifyTemperatureCelsius(celsius),
          source: TemperatureSource.thermalZoneFfi,
          latencyMicros: sw.elapsedMicroseconds,
          timestamp: DateTime.now(),
        ),
      );
    }

    final ndkStatus = _androidNdkReader();
    sw.stop();
    if (ndkStatus != null) {
      return right(
        TemperatureSample(
          thermalState: _mapNdkStatus(ndkStatus),
          source: TemperatureSource.thermalZoneFfi,
          latencyMicros: sw.elapsedMicroseconds,
          timestamp: DateTime.now(),
        ),
      );
    }

    return left(
      const UnsupportedFailure(
        'dart:ffi requiere libtemperature.so (Android/Linux) o temperature.dll (Windows) enlazada.',
      ),
    );
  }

  DeviceThermalState _mapNdkStatus(int status) => switch (status) {
    0 || 1 => DeviceThermalState.nominal,
    2 => DeviceThermalState.fair,
    3 => DeviceThermalState.serious,
    4 || 5 || 6 => DeviceThermalState.critical,
    _ => DeviceThermalState.unknown,
  };
}
