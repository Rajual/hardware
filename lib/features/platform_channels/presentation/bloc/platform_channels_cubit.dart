import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/device_info.dart';
import '../../domain/device_info_channel.dart';
import '../../domain/native_ticker_channel.dart';

abstract final class PlatformChannelsStrings {
  static String deviceError(String cause) =>
      'No se pudo leer la información del dispositivo: $cause';
  static String tickError(String cause) => 'Error en el ticker: $cause';
}

class PlatformChannelsState extends Equatable {
  const PlatformChannelsState({
    this.deviceInfo,
    this.loading = false,
    this.deviceError,
    this.lastTick,
    this.tickError,
    this.listening = false,
  });

  /// Últimos valores correctos; se conservan ante un fallo (Req. 11.2).
  final DeviceInfo? deviceInfo;
  final bool loading;
  final String? deviceError;
  final int? lastTick;
  final String? tickError;
  final bool listening;

  PlatformChannelsState copyWith({
    DeviceInfo? deviceInfo,
    bool? loading,
    String? deviceError,
    bool clearDeviceError = false,
    int? lastTick,
    String? tickError,
    bool clearTickError = false,
    bool? listening,
  }) => PlatformChannelsState(
    deviceInfo: deviceInfo ?? this.deviceInfo,
    loading: loading ?? this.loading,
    deviceError: clearDeviceError ? null : (deviceError ?? this.deviceError),
    lastTick: lastTick ?? this.lastTick,
    tickError: clearTickError ? null : (tickError ?? this.tickError),
    listening: listening ?? this.listening,
  );

  @override
  List<Object?> get props => [
    deviceInfo,
    loading,
    deviceError,
    lastTick,
    tickError,
    listening,
  ];
}

/// Cubit de la demo de Platform Channels (Req. 11.1-11.5).
class PlatformChannelsCubit extends Cubit<PlatformChannelsState> {
  PlatformChannelsCubit({
    required DeviceInfoChannel deviceChannel,
    required NativeTickerChannel tickerChannel,
  }) : _deviceChannel = deviceChannel,
       _tickerChannel = tickerChannel,
       super(const PlatformChannelsState());

  final DeviceInfoChannel _deviceChannel;
  final NativeTickerChannel _tickerChannel;
  StreamSubscription<dynamic>? _tickerSub;

  Future<void> fetchDeviceInfo() async {
    emit(state.copyWith(loading: true, clearDeviceError: true));
    final result = await _deviceChannel.getDeviceInfo();
    if (isClosed) return;
    result.match(
      (failure) => emit(
        state.copyWith(
          loading: false,
          deviceError: PlatformChannelsStrings.deviceError(failure.message),
        ),
      ),
      (info) => emit(
        state.copyWith(loading: false, deviceInfo: info, clearDeviceError: true),
      ),
    );
  }

  void startTicker() {
    if (state.listening) return;
    emit(state.copyWith(listening: true, clearTickError: true));
    _tickerSub?.cancel();
    _tickerSub = _tickerChannel.ticks().listen(
      (result) {
        if (isClosed) return;
        result.match(
          (failure) => emit(
            state.copyWith(
              tickError: PlatformChannelsStrings.tickError(failure.message),
              listening: false,
            ),
          ),
          (tick) => emit(
            state.copyWith(
              lastTick: tick,
              listening: true,
              clearTickError: true,
            ),
          ),
        );
      },
      onError: (Object e) {
        if (isClosed) return;
        emit(
          state.copyWith(
            tickError: PlatformChannelsStrings.tickError(e.toString()),
            listening: false,
          ),
        );
      },
      onDone: () {
        if (!isClosed) emit(state.copyWith(listening: false));
      },
    );
  }

  Future<void> stopTicker() async {
    await _tickerSub?.cancel();
    _tickerSub = null;
    if (!isClosed) emit(state.copyWith(listening: false));
  }

  @override
  Future<void> close() async {
    await _tickerSub?.cancel();
    return super.close();
  }
}
