import 'package:equatable/equatable.dart';

import '../../../../domain/entities/accel_sample.dart';
import '../../../../domain/entities/sampling_rate.dart';
import '../../../../domain/failures/hardware_failure.dart';

class AccelerometerState extends Equatable {
  const AccelerometerState({
    this.lastSample,
    this.rate = SamplingRate.normal,
    this.subscriptionActive = false,
    this.error,
  });

  final AccelSample? lastSample;
  final SamplingRate rate;
  final bool subscriptionActive;
  final HardwareFailure? error;

  AccelerometerState copyWith({
    AccelSample? lastSample,
    SamplingRate? rate,
    bool? subscriptionActive,
    HardwareFailure? error,
    bool clearError = false,
  }) {
    return AccelerometerState(
      lastSample: lastSample ?? this.lastSample,
      rate: rate ?? this.rate,
      subscriptionActive: subscriptionActive ?? this.subscriptionActive,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [lastSample, rate, subscriptionActive, error];
}
