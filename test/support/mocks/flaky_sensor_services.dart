import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/features/accelerometer/domain/accel_sample.dart';
import 'package:hardware/features/accelerometer/domain/accelerometer_service.dart';
import 'package:hardware/features/light_sensor/domain/light_sensor_service.dart';

import 'mock_accelerometer_service.dart';
import 'mock_light_sensor_service.dart';

/// Stream que emite [failure] al suscribirse y no se cierra.
Stream<Result<T>> _failing<T>(HardwareFailure failure) {
  late final StreamController<Result<T>> controller;
  controller = StreamController<Result<T>>(
    onListen: () => controller.add(left(failure)),
  );
  return controller.stream;
}

/// Acelerómetro de prueba que falla mientras [failing] sea verdadero y
/// después delega en [inner] (no se usa en producción).
class FlakyAccelerometerService implements AccelerometerService {
  FlakyAccelerometerService(
    this.inner, {
    this.failure = const IoFailure('sensor ocupado'),
  });

  final MockAccelerometerService inner;
  final HardwareFailure failure;
  bool failing = true;
  int watchCalls = 0;

  @override
  Stream<Result<AccelSample>> watch(SamplingRate rate) {
    watchCalls++;
    return failing ? _failing<AccelSample>(failure) : inner.watch(rate);
  }
}

/// Sensor de luz de prueba que falla mientras [failing] sea verdadero y
/// después delega en [inner] (no se usa en producción).
class FlakyLightSensorService implements LightSensorService {
  FlakyLightSensorService(
    this.inner, {
    this.failure = const IoFailure('sensor ocupado'),
  });

  final MockLightSensorService inner;
  final HardwareFailure failure;
  bool failing = true;
  int watchCalls = 0;

  @override
  Stream<Result<double>> watch() {
    watchCalls++;
    return failing ? _failing<double>(failure) : inner.watch();
  }
}
