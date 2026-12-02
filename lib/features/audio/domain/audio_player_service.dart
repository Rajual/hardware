import 'package:hardware/core/foundation/hardware_failure.dart';

enum AudioPlayerStatus { idle, playing, paused, completed }

abstract interface class AudioPlayerService {
  Future<Result<void>> play(String path);
  Future<Result<void>> pause();
  Future<Result<void>> stop();
  Stream<Result<AudioPlayerStatus>> status();
  Future<Result<void>> dispose();
}
