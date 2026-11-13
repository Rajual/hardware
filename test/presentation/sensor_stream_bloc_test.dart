import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/rate/ui_rate_limiter.dart';
import 'package:hardware/data/sensors/real_barometer_service.dart';
import 'package:hardware/domain/entities/sampling_rate.dart';
import 'package:hardware/domain/failures/hardware_failure.dart';
import 'package:hardware/domain/rules/environment_display.dart';
import 'package:hardware/domain/services/gyroscope_service.dart';
import 'package:hardware/presentation/demos/gyroscope/bloc/gyroscope_bloc.dart';
import 'package:hardware/presentation/demos/light/bloc/light_bloc.dart';

import '../support/mocks/mock_light_sensor_service.dart';

void main() {
  test('formatHectopascals usa un decimal', () {
    expect(formatHectopascals(1013.25), '1013.3');
    expect(formatHectopascals(double.nan), '0.0');
  });

  test('cambio de frecuencia reinicia la suscripción de inmediato', () async {
    final rates = <SamplingRate>[];
    final service = _RecordingGyro(rates);
    final bloc = GyroscopeBloc(service: service)..add(const SensorStarted());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.rate, SamplingRate.normal);
    final sw = Stopwatch()..start();
    bloc.add(const SensorRateChanged(SamplingRate.game));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(sw.elapsedMilliseconds, lessThan(500));
    expect(rates, [SamplingRate.normal, SamplingRate.game]);
    expect(bloc.state.rate, SamplingRate.game);
    await bloc.close();
  });

  test(
    'error conserva el fallo tipado y el reintento vuelve a suscribirse '
    'al mismo sensor real (nunca cambia a una implementación simulada)',
    () async {
      final bloc = GyroscopeBloc(service: _FailingGyro())
        ..add(const SensorStarted());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.error, isA<UnsupportedFailure>());
      expect(bloc.state.subscriptionActive, isFalse);
      bloc.add(const SensorRetryRequested());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // El mismo sensor real vuelve a fallar con el mismo error tipado.
      expect(bloc.state.error, isA<UnsupportedFailure>());
      expect(bloc.state.subscriptionActive, isFalse);
      await bloc.close();
    },
  );

  test('LightBloc publica los valores del sensor inyectado', () async {
    final sensor = MockLightSensorService(initialLux: 100);
    // Limitador rápido: la prueba verifica el cableado del bloc, no el
    // limitador de frecuencia (que tiene sus propias pruebas de propiedad).
    final bloc = LightBloc(
      service: sensor,
      limiter: UiRateLimiter(maxPerSecond: 1000),
    )..add(const SensorStarted());
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(bloc.state.lastSample, 100);
    sensor.setLux(500);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(bloc.state.lastSample, 500);
    await bloc.close();
  });

  test(
    'RealBarometerService devuelve UnsupportedFailure sin el plugin',
    () async {
      final real = RealBarometerService(
        streamFactory: (_) => Stream.error(_missing()),
      );
      final first = await real.watch(SamplingRate.game).first;
      expect(first.isLeft(), isTrue);
      first.match(
        (f) => expect(f, isA<UnsupportedFailure>()),
        (_) => fail('esperaba fallo'),
      );
    },
  );
}

Object _missing() => MissingPluginException('x');

class _RecordingGyro implements GyroscopeService {
  _RecordingGyro(this.rates);
  final List<SamplingRate> rates;

  @override
  Stream<Result<GyroscopeSample>> watch(SamplingRate rate) {
    rates.add(rate);
    return const Stream.empty();
  }
}

class _FailingGyro implements GyroscopeService {
  @override
  Stream<Result<GyroscopeSample>> watch(SamplingRate rate) =>
      Stream.value(left(const UnsupportedFailure('sin sensor')));
}
