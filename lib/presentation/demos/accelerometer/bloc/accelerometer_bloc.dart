import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rate/ui_rate_limiter.dart';
import '../../../../domain/entities/accel_sample.dart';
import '../../../../domain/entities/sampling_rate.dart';
import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/services/accelerometer_service.dart';
import 'accelerometer_event.dart';
import 'accelerometer_state.dart';

export 'accelerometer_event.dart';
export 'accelerometer_state.dart';

/// BLoC de la demo de acelerómetro (Req. 4.1, 4.5, 4.7-4.9, 13.5, 13.6, 13.8).
///
/// Un reintento vuelve a suscribirse al acelerómetro real; si vuelve a
/// fallar, se muestra el mismo error tipado con la misma acción de
/// reintento (nunca cambia a una implementación simulada).
class AccelerometerBloc extends Bloc<AccelerometerEvent, AccelerometerState> {
  AccelerometerBloc({
    required AccelerometerService service,
    UiRateLimiter<AccelSample>? limiter,
  }) : _service = service,
       _limiter = limiter ?? UiRateLimiter<AccelSample>(),
       super(const AccelerometerState()) {
    // restartable: un cambio de frecuencia cancela el procesamiento previo.
    on<AccelSubscriptionEvent>(
      _onSubscriptionEvent,
      transformer: restartable(),
    );
    on<AccelSampleReceived>(_onSample);
    on<AccelErrorReceived>(_onError);
  }

  final AccelerometerService _service;
  final UiRateLimiter<AccelSample> _limiter;

  StreamSubscription<dynamic>? _subscription;
  bool _paused = false;
  bool _wasActiveBeforePause = false;

  Future<void> _onSubscriptionEvent(
    AccelSubscriptionEvent event,
    Emitter<AccelerometerState> emit,
  ) async {
    switch (event) {
      case AccelStarted():
        _paused = false;
        _subscribe(emit, state.rate);
      case AccelRateChanged(:final rate):
        if (_paused) {
          emit(state.copyWith(rate: rate));
        } else {
          _subscribe(emit, rate);
        }
      case AccelRetryRequested():
        _paused = false;
        _subscribe(emit, state.rate);
      case AccelPaused():
        if (_paused) return;
        _paused = true;
        _wasActiveBeforePause = state.subscriptionActive;
        await _cancel();
        emit(state.copyWith(subscriptionActive: false));
      case AccelResumed():
        if (!_paused) return;
        _paused = false;
        if (_wasActiveBeforePause) _subscribe(emit, state.rate);
    }
  }

  void _subscribe(Emitter<AccelerometerState> emit, SamplingRate rate) {
    unawaited(_cancel());
    _limiter.reset();
    emit(state.copyWith(rate: rate, subscriptionActive: true));
    _subscription = _service
        .watch(rate)
        .listen(
          (result) => result.fold(
            (failure) => add(AccelErrorReceived(failure)),
            (sample) => add(AccelSampleReceived(sample)),
          ),
          onError: (Object e) => add(AccelErrorReceived(UnknownFailure('$e'))),
        );
  }

  Future<void> _cancel() async {
    final sub = _subscription;
    _subscription = null;
    await sub?.cancel();
  }

  void _onSample(AccelSampleReceived event, Emitter<AccelerometerState> emit) {
    if (_subscription == null) return;
    final accepted = _limiter.accept([
      Timestamped(event.sample, event.sample.at),
    ]);
    if (accepted.isEmpty) return;
    // Una muestra válida oculta el error (Req. 4.8).
    emit(
      state.copyWith(
        lastSample: event.sample,
        subscriptionActive: true,
        clearError: true,
      ),
    );
  }

  Future<void> _onError(
    AccelErrorReceived event,
    Emitter<AccelerometerState> emit,
  ) async {
    await _cancel();
    // Conserva la última muestra (Req. 4.7).
    emit(state.copyWith(subscriptionActive: false, error: event.failure));
  }

  @override
  Future<void> close() async {
    await _cancel();
    return super.close();
  }
}
