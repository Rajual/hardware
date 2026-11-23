import 'package:hardware/core/feature/hardware_failure.dart';

abstract interface class LightSensorService {
  /// Iluminancia en lux.
  Stream<Result<double>> watch();
}
