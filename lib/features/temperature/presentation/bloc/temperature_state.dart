import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/temperature_sample.dart';
import '../../domain/temperature_service.dart';

class TemperatureState {
  const TemperatureState({
    this.mechanism = TemperatureMechanism.auto,
    this.sample,
    this.loading = false,
    this.failure,
  });

  final TemperatureMechanism mechanism;
  final TemperatureSample? sample;
  final bool loading;
  final HardwareFailure? failure;

  TemperatureState copyWith({
    TemperatureMechanism? mechanism,
    TemperatureSample? sample,
    bool? loading,
    HardwareFailure? failure,
    bool clearSample = false,
    bool clearFailure = false,
  }) => TemperatureState(
    mechanism: mechanism ?? this.mechanism,
    sample: clearSample ? null : (sample ?? this.sample),
    loading: loading ?? this.loading,
    failure: clearFailure ? null : (failure ?? this.failure),
  );
}
