import '../entities/accel_sample.dart';
import '../entities/sampling_rate.dart';
import '../failures/hardware_failure.dart';

abstract interface class AccelerometerService {
  Stream<Result<AccelSample>> watch(SamplingRate rate);
}
