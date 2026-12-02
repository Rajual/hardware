import 'package:equatable/equatable.dart';

import '../../domain/device_info.dart';
import '../../domain/jni_device_info_sample.dart';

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
