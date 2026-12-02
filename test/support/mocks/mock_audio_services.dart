import 'dart:async';
import 'dart:math' as math;

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/audio/domain/audio_player_service.dart';
import 'package:hardware/features/audio/domain/audio_recorder_service.dart';

/// Dobles de prueba para las demos de audio (no se usan en producción).
///
/// Grabadora simulada: niveles sintéticos, sin micrófono ni archivos.
class MockAudioRecorderService implements AudioRecorderService {
  MockAudioRecorderService({this.interval = const Duration(milliseconds: 100)});

  final Duration interval;
  bool _recording = false;
  int _counter = 0;
  final _controllers = <StreamController<Result<double>>>[];

  bool get isRecording => _recording;

  @override
  Future<Result<void>> start() async {
    _recording = true;
    return right(null);
  }

  @override
  Future<Result<String>> stop() async {
    _recording = false;
    _counter++;
    return right('mock://audio/grabacion_$_counter.m4a');
  }

  @override
  Stream<Result<double>> amplitude() {
    Timer? timer;
    var tick = 0;
    late final StreamController<Result<double>> controller;
    controller = StreamController<Result<double>>(
      onListen: () {
        timer = Timer.periodic(interval, (_) {
          if (!_recording || controller.isClosed) return;
          tick++;
          controller.add(right(-60 + 40 * math.sin(tick / 5)));
        });
      },
      onCancel: () {
        timer?.cancel();
        _controllers.remove(controller);
      },
    );
    _controllers.add(controller);
    return controller.stream;
  }

  @override
  Future<Result<void>> dispose() async {
    _recording = false;
    for (final c in List.of(_controllers)) {
      await c.close();
    }
    _controllers.clear();
    return right(null);
  }
}

/// Reproductor simulado: solo cambia de estado.
class MockAudioPlayerService implements AudioPlayerService {
  final _controller = StreamController<Result<AudioPlayerStatus>>.broadcast();
  AudioPlayerStatus _status = AudioPlayerStatus.idle;
  bool _disposed = false;

  void _emit(AudioPlayerStatus s) {
    _status = s;
    if (!_disposed) _controller.add(right(s));
  }

  @override
  Future<Result<void>> play(String path) async {
    if (_disposed) return left(const UnknownFailure('Reproductor liberado'));
    _emit(AudioPlayerStatus.playing);
    return right(null);
  }

  @override
  Future<Result<void>> pause() async {
    if (_status == AudioPlayerStatus.playing) _emit(AudioPlayerStatus.paused);
    return right(null);
  }

  @override
  Future<Result<void>> stop() async {
    _emit(AudioPlayerStatus.idle);
    return right(null);
  }

  @override
  Stream<Result<AudioPlayerStatus>> status() => _controller.stream;

  @override
  Future<Result<void>> dispose() async {
    _disposed = true;
    await _controller.close();
    return right(null);
  }
}
