import 'package:hardware/core/foundation/hardware_failure.dart';

abstract interface class AudioRecorderService {
  Future<Result<void>> start();

  /// Devuelve la ruta del archivo grabado.
  Future<Result<String>> stop();

  /// Nivel de amplitud en dB.
  Stream<Result<double>> amplitude();
  Future<Result<void>> dispose();
}
