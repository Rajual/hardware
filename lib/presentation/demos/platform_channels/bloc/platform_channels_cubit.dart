import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/device_info.dart';
import '../../../../domain/services/device_info_channel.dart';
import '../../../../domain/services/native_ticker_channel.dart';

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
  }) : _device = deviceChannel,
       _ticker = tickerChannel,
       super(const PlatformChannelsState());

  final DeviceInfoChannel _device;
  final NativeTickerChannel _ticker;
  StreamSubscription<dynamic>? _sub;

  /// Carga la información del dispositivo; también sirve de reintento.
  Future<void> loadDeviceInfo() async {
    if (state.loading) return;
    emit(state.copyWith(loading: true, clearDeviceError: true));
    final result = await _device.getDeviceInfo();
    if (isClosed) return;
    result.match(
      (f) => emit(
        state.copyWith(
          loading: false,
          deviceError: PlatformChannelsStrings.deviceError(f.message),
        ),
      ),
      (info) => emit(state.copyWith(loading: false, deviceInfo: info)),
    );
  }

  /// Suscribe al EventChannel; cancelar libera el lado nativo (Req. 11.4).
  void startTicker() {
    if (_sub != null) return;
    emit(state.copyWith(listening: true, clearTickError: true));
    _sub = _ticker.ticks().listen((r) {
      if (isClosed) return;
      r.match(
        (f) => emit(
          state.copyWith(
            tickError: PlatformChannelsStrings.tickError(f.message),
          ),
        ),
        (v) => emit(state.copyWith(lastTick: v, clearTickError: true)),
      );
    });
  }

  Future<void> stopTicker() async {
    final sub = _sub;
    _sub = null;
    await sub?.cancel();
    if (!isClosed) emit(state.copyWith(listening: false));
  }

  @override
  Future<void> close() async {
    final sub = _sub;
    _sub = null;
    await sub?.cancel();
    return super.close();
  }
}
