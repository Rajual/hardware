import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/core/sensor_stream/ui_rate_limiter.dart';

import 'sensor_stream_event.dart';
import 'sensor_stream_state.dart';

export 'sensor_stream_event.dart';
export 'sensor_stream_state.dart';

/// Función que abre el stream de un sensor con la frecuencia dada.
typedef SensorWatch<T> = Stream<Result<T>> Function(SamplingRate rate);

/// BLoC genérico de las demos de sensores con suscripción (Req. 7.1, 7.2,
/// 7.8, 7.12, 13.5, 13.6).
///
/// - `restartable()` en los eventos de suscripción: un cambio de frecuencia
///   cancela la suscripción previa y crea otra de inmediato (< 500 ms).
/// - Frecuencia por defecto: 200 ms (la de menor tasa).
/// - [UiRateLimiter] a 30 emisiones/s hacia la interfaz.
/// - Pausa/reanudación por ciclo de vida.
/// - Un reintento vuelve a suscribirse al mismo sensor real; si vuelve a
///   fallar, se muestra el mismo error tipado con la misma acción de
///   reintento (nunca cambia a una implementación simulada).
class SensorStreamBloc<T>
    extends Bloc<SensorStreamEvent, SensorStreamState<T>> {
  SensorStreamBloc({
    required SensorWatch<T> watch,
    required DateTime Function(T sample) timeOf,
    UiRateLimiter<T>? limiter,
  }) : _watch = watch,
       _timeOf = timeOf,
       _limiter = limiter ?? UiRateLimiter<T>(),
       super(SensorStreamState<T>()) {
    on<SensorSubscriptionEvent>(
      _onSubscriptionEvent,
      transformer: restartable(),
    );
    on<SensorSampleReceived<T>>(_onSample);
    on<SensorErrorReceived>(_onError);
  }

  final SensorWatch<T> _watch;
  final DateTime Function(T sample) _timeOf;
  final UiRateLimiter<T> _limiter;

  StreamSubscription<dynamic>? _subscription;
  bool _paused = false;
  bool _wasActiveBeforePause = false;

  Future<void> _onSubscriptionEvent(
    SensorSubscriptionEvent event,
    Emitter<SensorStreamState<T>> emit,
  ) async {
    switch (event) {
      case SensorStarted():
        _paused = false;
        _subscribe(emit, state.rate);
      case SensorRateChanged(:final rate):
        if (_paused) {
          emit(state.copyWith(rate: rate));
        } else {
          _subscribe(emit, rate);
        }
      case SensorRetryRequested():
        _paused = false;
        _subscribe(emit, state.rate);
      case SensorPaused():
        if (_paused) return;
        _paused = true;
        _wasActiveBeforePause = state.subscriptionActive;
        await _cancel();
        emit(state.copyWith(subscriptionActive: false));
      case SensorResumed():
        if (!_paused) return;
        _paused = false;
        if (_wasActiveBeforePause) _subscribe(emit, state.rate);
    }
  }

  void _subscribe(Emitter<SensorStreamState<T>> emit, SamplingRate rate) {
    unawaited(_cancel());
    _limiter.reset();
    emit(state.copyWith(rate: rate, subscriptionActive: true));
    _subscription = _watch(rate).listen(
      (result) => result.fold(
        (failure) => add(SensorErrorReceived(failure)),
        (sample) => add(SensorSampleReceived<T>(sample)),
      ),
      onError: (Object e) => add(SensorErrorReceived(UnknownFailure('$e'))),
    );
  }

  Future<void> _cancel() async {
    final sub = _subscription;
    _subscription = null;
    await sub?.cancel();
  }

  void _onSample(
    SensorSampleReceived<T> event,
    Emitter<SensorStreamState<T>> emit,
  ) {
    if (_subscription == null) return;
    final accepted = _limiter.accept([
      Timestamped<T>(event.sample, _timeOf(event.sample)),
    ]);
    if (accepted.isEmpty) return;
    emit(
      state.copyWith(
        lastSample: event.sample,
        subscriptionActive: true,
        clearError: true,
      ),
    );
  }

  Future<void> _onError(
    SensorErrorReceived event,
    Emitter<SensorStreamState<T>> emit,
  ) async {
    await _cancel();
    // Conserva la última muestra (Req. 7.12).
    emit(state.copyWith(subscriptionActive: false, error: event.failure));
  }

  @override
  Future<void> close() async {
    await _cancel();
    return super.close();
  }
}
