import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/device_info.dart';
import '../../domain/device_info_channel.dart';
import '../../domain/jni_device_info_sample.dart';
import '../../domain/native_ticker_channel.dart';

abstract final class PlatformChannelsStrings {
  static String deviceError(String cause) =>
      'No se pudo leer la información del dispositivo: $cause';
  static String tickError(String cause) => 'Error en el ticker: $cause';
}

class PlatformChannelsState extends Equatable {
  const PlatformChannelsState({
    this.deviceInfo,
    this.pigeonMicros,
    this.jniSample,
    this.jniError,
    this.loading = false,
    this.deviceError,
    this.lastTick,
    this.tickError,
    this.listening = false,
  });

  /// Últimos valores correctos vía Pigeon; se conservan ante un fallo (Req. 11.2).
  final DeviceInfo? deviceInfo;

  /// Tiempo medido en microsegundos (µs) de la llamada asíncrona vía Pigeon.
  final int? pigeonMicros;

  /// Muestra leída directamente desde Dart vía `package:jni` (síncrona).
  final JniDeviceInfoSample? jniSample;
  final String? jniError;

  final bool loading;
  final String? deviceError;
  final int? lastTick;
  final String? tickError;
  final bool listening;

  PlatformChannelsState copyWith({
    DeviceInfo? deviceInfo,
    int? pigeonMicros,
    JniDeviceInfoSample? jniSample,
    String? jniError,
    bool clearJniError = false,
    bool? loading,
    String? deviceError,
    bool clearDeviceError = false,
    int? lastTick,
    String? tickError,
    bool clearTickError = false,
    bool? listening,
  }) => PlatformChannelsState(
    deviceInfo: deviceInfo ?? this.deviceInfo,
    pigeonMicros: pigeonMicros ?? this.pigeonMicros,
    jniSample: jniSample ?? this.jniSample,
    jniError: clearJniError ? null : (jniError ?? this.jniError),
    loading: loading ?? this.loading,
    deviceError: clearDeviceError ? null : (deviceError ?? this.deviceError),
    lastTick: lastTick ?? this.lastTick,
    tickError: clearTickError ? null : (tickError ?? this.tickError),
    listening: listening ?? this.listening,
  );

  @override
  List<Object?> get props => [
    deviceInfo,
    pigeonMicros,
    jniSample,
    jniError,
    loading,
    deviceError,
    lastTick,
    tickError,
    listening,
  ];
}

/// Cubit de la demo de Platform Channels y Direct JNI Interop (Req. 11.1-11.5).
class PlatformChannelsCubit extends Cubit<PlatformChannelsState> {
  PlatformChannelsCubit({
    required DeviceInfoChannel deviceChannel,
    required NativeTickerChannel tickerChannel,
    DirectJniReader jniReader = unsupportedDirectJniReader,
  }) : _deviceChannel = deviceChannel,
       _tickerChannel = tickerChannel,
       _jniReader = jniReader,
       super(const PlatformChannelsState());

  final DeviceInfoChannel _deviceChannel;
  final NativeTickerChannel _tickerChannel;
  final DirectJniReader _jniReader;
  StreamSubscription<dynamic>? _tickerSub;

  Future<void> fetchDeviceInfo() async {
    emit(state.copyWith(loading: true, clearDeviceError: true));
    final watch = Stopwatch()..start();
    final result = await _deviceChannel.getDeviceInfo();
    watch.stop();
    if (isClosed) return;
    result.match(
      (failure) => emit(
        state.copyWith(
          loading: false,
          deviceError: PlatformChannelsStrings.deviceError(failure.message),
        ),
      ),
      (info) => emit(
        state.copyWith(
          loading: false,
          deviceInfo: info,
          pigeonMicros: watch.elapsedMicroseconds,
          clearDeviceError: true,
        ),
      ),
    );
  }

  /// Invoca `android.os.Build` directamente desde Dart usando `package:jni`
  /// de forma 100% síncrona y liberando las referencias con `Arena`.
  void fetchViaDirectJni() {
    final result = _jniReader();
    if (isClosed) return;
    result.match(
      (failure) => emit(
        state.copyWith(jniError: failure.message),
      ),
      (sample) => emit(
        state.copyWith(
          jniSample: sample,
          deviceInfo: state.deviceInfo ?? sample.info,
          clearJniError: true,
        ),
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
