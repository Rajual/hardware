import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';

import 'accel_sample.dart';

abstract interface class AccelerometerService {
  Stream<Result<AccelSample>> watch(SamplingRate rate);
}
