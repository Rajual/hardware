import 'package:flutter/services.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';

import '../domain/temperature_sample.dart';

/// DataSource 2: Lectura asíncrona mediante Platform Channel (`MethodChannel`).
///
/// Flujo de implementación:
/// 1. Conecta al canal tipado por nombre `'hardware/temperature'`.
/// 2. Serializa la petición con `StandardMessageCodec` hacia Kotlin/Swift.
/// 3. Recibe el mapa `{celsius, thermalState, source}` y mide la latencia.
/// 4. Traduce la respuesta nativa a [TemperatureSample].
class TemperatureChannelDataSource {
  TemperatureChannelDataSource({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('hardware/temperature');

  final MethodChannel _channel;

  Future<Result<TemperatureSample>> read() => guard(() async {
    final sw = Stopwatch()..start();
    final raw = await _channel.invokeMapMethod<String, dynamic>(
      'readTemperature',
    );
    sw.stop();

    if (raw == null) {
      throw const UnsupportedFailure(
        'El canal nativo MethodChannel(hardware/temperature) no devolvió datos.',
      );
    }

    final celsius = (raw['celsius'] as num?)?.toDouble();
    final stateStr = raw['thermalState'] as String?;
    final sourceStr = raw['source'] as String?;

    return TemperatureSample(
      celsius: celsius,
      thermalState: _parseState(stateStr, celsius),
      source: _parseSource(sourceStr),
      latencyMicros: sw.elapsedMicroseconds,
      timestamp: DateTime.now(),
    );
  });

  DeviceThermalState _parseState(String? raw, double? celsius) => switch (raw) {
    'nominal' => DeviceThermalState.nominal,
    'fair' => DeviceThermalState.fair,
    'serious' => DeviceThermalState.serious,
    'critical' => DeviceThermalState.critical,
    _ => celsius != null
        ? classifyTemperatureCelsius(celsius)
        : DeviceThermalState.unknown,
  };

  TemperatureSource _parseSource(String? raw) => switch (raw) {
    'battery' => TemperatureSource.batterySensor,
    'ambient' => TemperatureSource.ambientSensor,
    'processInfo' => TemperatureSource.processInfoThermal,
    _ => TemperatureSource.batterySensor,
  };
}
