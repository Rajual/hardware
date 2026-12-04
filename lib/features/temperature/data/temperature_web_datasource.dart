import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../domain/temperature_sample.dart';
import 'temperature_native.dart';

/// DataSource 3: Lectura en navegador Web mediante `dart:js_interop`.
///
/// Flujo de implementación:
/// 1. Verifica `window.PressureObserver` (W3C Compute Pressure API).
/// 2. Observa `'cpu'` y traduce `nominal/fair/serious/critical` a dominio.
/// 3. Si el navegador no lo expone, degrada limpiamente con [UnsupportedFailure].
class TemperatureWebDataSource {
  TemperatureWebDataSource({Future<String?> Function()? reader})
    : _reader = reader ?? readWebThermalState;

  final Future<String?> Function() _reader;

  Future<Result<TemperatureSample>> read() async {
    final sw = Stopwatch()..start();
    final webState = await _reader();
    sw.stop();

    if (webState == null) {
      return left(
        const UnsupportedFailure(
          'Este navegador no expone la W3C Compute Pressure API ni sensores térmicos.',
        ),
      );
    }

    return right(
      TemperatureSample(
        thermalState: _parseState(webState),
        source: TemperatureSource.webComputePressure,
        latencyMicros: sw.elapsedMicroseconds,
        timestamp: DateTime.now(),
      ),
    );
  }

  DeviceThermalState _parseState(String raw) => switch (raw) {
    'nominal' => DeviceThermalState.nominal,
    'fair' => DeviceThermalState.fair,
    'serious' => DeviceThermalState.serious,
    'critical' => DeviceThermalState.critical,
    _ => DeviceThermalState.unknown,
  };
}
