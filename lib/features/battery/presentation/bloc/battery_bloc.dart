import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/battery_service.dart';
import 'battery_event.dart';
import 'battery_state.dart';

export 'battery_event.dart';
export 'battery_state.dart';

/// BLoC de la demo de batería (Req. 10.1, 10.2, 10.3, 10.14).
///
/// Si el servicio real falla, se muestra el motivo tipado; un reintento
/// vuelve a suscribirse al mismo servicio real (nunca cambia a una
/// implementación simulada).
class BatteryBloc extends Bloc<BatteryEvent, BatteryState> {
  BatteryBloc({required BatteryService service})
    : _service = service,
      super(const BatteryState()) {
    on<BatteryStarted>(_onStarted);
    on<BatteryStatusReceived>(
      (e, emit) => emit(
        state.copyWith(
          level: e.status.level,
          charge: e.status.state,
          clearError: true,
        ),
      ),
    );
    on<BatteryErrorReceived>(_onError);
  }

  final BatteryService _service;
  StreamSubscription<dynamic>? _sub;

  void _safeAdd(BatteryEvent e) {
    if (!isClosed) add(e);
  }

  Future<void> _listen() async {
    await _sub?.cancel();
    _sub = _service.watch().listen((r) {
      r.fold(
        (f) => _safeAdd(BatteryErrorReceived(f)),
        (s) => _safeAdd(BatteryStatusReceived(s)),
      );
    });
  }

  Future<void> _onStarted(
    BatteryStarted event,
    Emitter<BatteryState> emit,
  ) async {
    await _listen();
    emit(state.copyWith(subscribed: true));
  }

  Future<void> _onError(
    BatteryErrorReceived event,
    Emitter<BatteryState> emit,
  ) async {
    emit(
      state.copyWith(subscribed: false, errorMessage: event.failure.message),
    );
  }

  @override
  Future<void> close() async {
    final sub = _sub;
    _sub = null;
    await sub?.cancel();
    return super.close();
  }
}
