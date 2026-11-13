import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/services/battery_service.dart';

sealed class BatteryEvent extends Equatable {
  const BatteryEvent();

  @override
  List<Object?> get props => [];
}

final class BatteryStarted extends BatteryEvent {
  const BatteryStarted();
}

final class BatteryStatusReceived extends BatteryEvent {
  const BatteryStatusReceived(this.status);

  final BatteryStatus status;

  @override
  List<Object?> get props => [status.level, status.state];
}

final class BatteryErrorReceived extends BatteryEvent {
  const BatteryErrorReceived(this.failure);

  final HardwareFailure failure;

  @override
  List<Object?> get props => [failure];
}

class BatteryState extends Equatable {
  const BatteryState({
    this.level,
    this.charge = BatteryChargeState.unknown,
    this.errorMessage,
    this.subscribed = false,
  });

  /// Nivel en [0, 100]; `null` mientras no hay lectura.
  final int? level;
  final BatteryChargeState charge;

  /// Motivo del último fallo (Req. 10.3); se borra en cuanto llega una
  /// lectura válida.
  final String? errorMessage;
  final bool subscribed;

  BatteryState copyWith({
    int? level,
    BatteryChargeState? charge,
    String? errorMessage,
    bool clearError = false,
    bool? subscribed,
  }) => BatteryState(
    level: level ?? this.level,
    charge: charge ?? this.charge,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    subscribed: subscribed ?? this.subscribed,
  );

  @override
  List<Object?> get props => [level, charge, errorMessage, subscribed];
}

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
