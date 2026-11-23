import 'dart:async';
import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/features/accelerometer/domain/accel_sample.dart';
import 'package:hardware/features/accelerometer/domain/accelerometer_service.dart';

/// Doble de prueba para la demo de acelerómetro (no se usa en producción):
/// valores sintéticos y arrastre manual.
class MockAccelerometerService implements AccelerometerService {
  MockAccelerometerService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// Aceleración gravitatoria aproximada en m/s².
  static const double gravity = 9.81;

  double _dragX = 0;
  double _dragY = 0;
  bool _dragging = false;
  int _tick = 0;

  /// Aplica un arrastre normalizado [-1, 1] en cada eje; se traduce a
  /// inclinación del dispositivo simulado.
  void drag(double dx, double dy) {
    _dragging = true;
    _dragX = dx.isFinite ? dx.clamp(-1.0, 1.0) : 0;
    _dragY = dy.isFinite ? dy.clamp(-1.0, 1.0) : 0;
  }

  /// Termina el arrastre y vuelve a los valores simulados automáticos.
  void endDrag() {
    _dragging = false;
    _dragX = 0;
    _dragY = 0;
  }

  AccelSample _next() {
    final double x;
    final double y;
    final double z;
    if (_dragging) {
      x = _dragX * gravity;
      y = _dragY * gravity;
      z = math.sqrt(math.max(0, gravity * gravity - x * x - y * y));
    } else {
      final t = _tick / 10.0;
      x = math.sin(t) * 2;
      y = math.cos(t * 0.7) * 2;
      z = gravity + math.sin(t * 0.3) * 0.2;
    }
    _tick++;
    return AccelSample(x: x, y: y, z: z, at: _clock());
  }

  @override
  Stream<Result<AccelSample>> watch(SamplingRate rate) {
    Timer? timer;
    late final StreamController<Result<AccelSample>> controller;
    controller = StreamController<Result<AccelSample>>(
      onListen: () {
        timer = Timer.periodic(Duration(milliseconds: rate.milliseconds), (_) {
          if (!controller.isClosed) controller.add(right(_next()));
        });
      },
      onCancel: () {
        timer?.cancel();
        timer = null;
      },
      onPause: () => timer?.cancel(),
      onResume: () {
        timer?.cancel();
        timer = Timer.periodic(Duration(milliseconds: rate.milliseconds), (_) {
          if (!controller.isClosed) controller.add(right(_next()));
        });
      },
    );
    return controller.stream;
  }
}
