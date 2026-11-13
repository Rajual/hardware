import '../entities/sampling_rate.dart';
import '../failures/hardware_failure.dart';

class BarometerSample {
  const BarometerSample({required this.hectopascals, required this.at});
  final double hectopascals;
  final DateTime at;
}

abstract interface class BarometerService {
  Stream<Result<BarometerSample>> watch(SamplingRate rate);
}
