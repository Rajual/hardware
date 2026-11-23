import 'dart:async';
import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/features/gyroscope/domain/gyroscope_service.dart';

/// Doble de prueba para la demo de giroscopio (no se usa en producción):
/// velocidades angulares sintéticas.
class MockGyroscopeService implements GyroscopeService {
  MockGyroscopeService({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  int _tick = 0;

  GyroscopeSample _next() {
    final t = _tick++ / 10.0;
    return GyroscopeSample(
      x: math.sin(t) * 0.8,
      y: math.cos(t * 0.7) * 0.6,
      z: math.sin(t * 0.3) * 0.3,
      at: _clock(),
    );
  }

  @override
  Stream<Result<GyroscopeSample>> watch(SamplingRate rate) {
    Timer? timer;
    late final StreamController<Result<GyroscopeSample>> controller;
    void start() {
      timer?.cancel();
      timer = Timer.periodic(Duration(milliseconds: rate.milliseconds), (_) {
        if (!controller.isClosed) controller.add(right(_next()));
      });
    }

    controller = StreamController<Result<GyroscopeSample>>(
      onListen: start,
      onCancel: () {
        timer?.cancel();
        timer = null;
      },
      onPause: () => timer?.cancel(),
      onResume: start,
    );
    return controller.stream;
  }
}
