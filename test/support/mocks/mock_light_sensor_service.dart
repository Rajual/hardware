import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/light_sensor/domain/light_sensor_service.dart';

/// Doble de prueba para la demo del sensor de luz (no se usa en producción):
/// se controla con [setLux].
class MockLightSensorService implements LightSensorService {
  MockLightSensorService({double initialLux = 300})
    : _lux = _sanitize(initialLux);

  /// Rango de valores admitido en lux.
  static const double maxLux = 2000;

  double _lux;
  final Set<StreamController<Result<double>>> _controllers = {};

  /// Valor actual en lux.
  double get lux => _lux;

  static double _sanitize(double v) => v.isFinite ? v.clamp(0.0, maxLux) : 0;

  /// Fija la iluminancia y la emite a los suscriptores activos.
  void setLux(double value) {
    _lux = _sanitize(value);
    for (final c in _controllers) {
      if (!c.isClosed && !c.isPaused) c.add(right(_lux));
    }
  }

  @override
  Stream<Result<double>> watch() {
    late final StreamController<Result<double>> controller;
    controller = StreamController<Result<double>>(
      onListen: () => controller.add(right(_lux)),
      onCancel: () => _controllers.remove(controller),
    );
    _controllers.add(controller);
    return controller.stream;
  }
}
