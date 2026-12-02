import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show left;
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/secure_logger.dart';

import '../../domain/network_service.dart';
import 'network_event.dart';
import 'network_state.dart';

export 'network_event.dart';
export 'network_state.dart';

/// Demo de red (Req. 8.1–8.4, 8.17).
class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  NetworkBloc({required NetworkService service})
    : _service = service,
      super(const NetworkState()) {
    on<NetworkStarted>(_onStarted, transformer: restartable());
    on<NetworkRetryRequested>(_onStarted, transformer: restartable());
    on<NetworkUpdated>(_onUpdated, transformer: sequential());
  }

  final NetworkService _service;
  StreamSubscription<Result<NetworkInfo>>? _sub;

  Future<void> _onStarted(
    NetworkEvent event,
    Emitter<NetworkState> emit,
  ) async {
    await _sub?.cancel();
    emit(state.copyWith(loading: true, clearFailure: true));
    final current = await _service.current();
    current.fold(
      (f) => emit(
        state.copyWith(failure: f, loading: false, subscriptionActive: false),
      ),
      (info) {
        _log(info);
        emit(state.copyWith(info: info, loading: false, clearFailure: true));
      },
    );
    // Cambios de conexión: llegan en < 2 s al venir del stream del plugin.
    _sub = _service.watch().listen(
      (r) {
        if (!isClosed) add(NetworkUpdated(r));
      },
      onError: (Object _) {
        if (!isClosed) {
          add(
            NetworkUpdated(
              _failure(const UnknownFailure('Error observando la red')),
            ),
          );
        }
      },
    );
    emit(state.copyWith(subscriptionActive: true));
  }

  Result<NetworkInfo> _failure(HardwareFailure f) => left(f);

  void _onUpdated(NetworkUpdated event, Emitter<NetworkState> emit) {
    event.result.fold(
      (f) => emit(state.copyWith(failure: f, subscriptionActive: false)),
      (info) {
        _log(info);
        emit(state.copyWith(info: info, clearFailure: true));
      },
    );
  }

  void _log(NetworkInfo info) {
    SecureLogger.log(
      'Red: ${info.kinds.map((k) => k.name).join(',')} '
      'ssid=${info.ssid ?? '-'} ip=${info.ipAddress ?? '-'}',
      values: [
        if (info.ssid != null) SensitiveValue(info.ssid!),
        if (info.ipAddress != null) SensitiveValue(info.ipAddress!),
      ],
      name: 'network',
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
