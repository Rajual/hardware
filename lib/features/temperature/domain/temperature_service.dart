import 'package:hardware/core/foundation/hardware_failure.dart';

import 'temperature_sample.dart';

/// Mecanismo de comunicación nativa elegido para consultar la temperatura.
enum TemperatureMechanism {
  auto,
  ffi,
  channel,
}

/// Contrato de dominio para consultar la temperatura del dispositivo.
abstract interface class TemperatureService {
  Future<Result<TemperatureSample>> read();
  Future<Result<TemperatureSample>> readViaFfi();
  Future<Result<TemperatureSample>> readViaChannel();
}
