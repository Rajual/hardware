import 'package:equatable/equatable.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';

class SensorStreamState<T> extends Equatable {
  const SensorStreamState({
    this.lastSample,
    this.rate = SamplingRate.normal,
    this.subscriptionActive = false,
    this.error,
  });

  final T? lastSample;

  /// Por defecto la de menor tasa de muestras (200 ms, Req. 13.5).
  final SamplingRate rate;
  final bool subscriptionActive;
  final HardwareFailure? error;

  SensorStreamState<T> copyWith({
    T? lastSample,
    SamplingRate? rate,
    bool? subscriptionActive,
    HardwareFailure? error,
    bool clearError = false,
  }) {
    return SensorStreamState<T>(
      lastSample: lastSample ?? this.lastSample,
      rate: rate ?? this.rate,
      subscriptionActive: subscriptionActive ?? this.subscriptionActive,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [lastSample, rate, subscriptionActive, error];
}
