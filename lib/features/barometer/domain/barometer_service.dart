import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';

class BarometerSample {
  const BarometerSample({required this.hectopascals, required this.at});
  final double hectopascals;
  final DateTime at;
}

abstract interface class BarometerService {
  Stream<Result<BarometerSample>> watch(SamplingRate rate);
}
