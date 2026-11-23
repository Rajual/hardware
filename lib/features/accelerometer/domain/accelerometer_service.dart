import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';

import 'accel_sample.dart';

abstract interface class AccelerometerService {
  Stream<Result<AccelSample>> watch(SamplingRate rate);
}
