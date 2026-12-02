import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';

import '../../domain/audio_player_service.dart';
import '../../domain/audio_recorder_service.dart';
import '../../domain/audio_rules.dart';
import 'audio_event.dart';
import 'audio_state.dart';

export 'audio_event.dart';
export 'audio_state.dart';

/// Duración máxima de una grabación de audio: 5 minutos (Req. 9.6).
const Duration kAudioRecordingLimit = Duration(minutes: 5);

/// Plazo máximo para detener y liberar recursos al cerrar (Req. 9.12).
const Duration kAudioCloseBudget = Duration(milliseconds: 450);

/// Borra archivos de audio temporales (Req. 14.8). Nunca debe lanzar.
typedef AudioFilesDeleter =
    Future<DeletionReport> Function(Iterable<String> paths);

/// BLoC de la demo de audio (Req. 9.1-9.6, 9.12, 14.7, 14.8).
class AudioBloc extends Bloc<AudioEvent, AudioState> {
  AudioBloc({
    required AudioRecorderService recorder,
    required AudioPlayerService player,
    required AudioFilesDeleter deleteFiles,
    Duration limit = kAudioRecordingLimit,
    Duration tickInterval = const Duration(milliseconds: 250),
  }) : _recorder = recorder,
       _player = player,
       _deleteFiles = deleteFiles,
       _limit = limit,
       _tickInterval = tickInterval,
       super(const AudioState()) {
    on<AudioRecordRequested>(_onRecord, transformer: droppable());
    on<AudioStopRequested>((e, emit) => _stopRecording(emit));
    on<AudioPlayRequested>(_onPlay, transformer: restartable());
    on<AudioPauseRequested>(_onPause);
    on<AudioPlaybackStopRequested>(_onPlaybackStop);
    on<AudioLevelReceived>(_onLevel);
    on<AudioTicked>(_onTick);
    on<AudioPlayerStatusReceived>(_onPlayerStatus);
    on<AudioErrorReceived>(_onError);

    _playerSub = _player.status().listen((r) {
      r.fold(
        (f) => _safeAdd(AudioErrorReceived(f.message)),
        (s) => _safeAdd(AudioPlayerStatusReceived(s)),
      );
    });
  }

  final AudioRecorderService _recorder;
  final AudioPlayerService _player;
  final AudioFilesDeleter _deleteFiles;
  final Duration _limit;
  final Duration _tickInterval;

  StreamSubscription<dynamic>? _levelSub;
  StreamSubscription<dynamic>? _playerSub;
  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();

  void _safeAdd(AudioEvent e) {
    if (!isClosed) add(e);
  }

  Future<void> _stopCapture() async {
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
    final sub = _levelSub;
    _levelSub = null;
    await sub?.cancel();
  }

  Future<void> _onRecord(
    AudioRecordRequested event,
    Emitter<AudioState> emit,
  ) async {
    if (state.recordingStatus != AudioRecordingStatus.idle) return;
    final started = await _recorder.start();
    if (isClosed) {
      await _recorder.stop();
      return;
    }
    started.fold(
      (f) => emit(
        state.copyWith(
          recordingStatus: AudioRecordingStatus.idle,
          errorMessage: _describe(f),
          clearLevel: true,
          elapsed: Duration.zero,
        ),
      ),
      (_) {
        _stopwatch
          ..reset()
          ..start();
        _levelSub = _recorder.amplitude().listen((r) {
          r.fold(
            (f) => _safeAdd(AudioErrorReceived(_describe(f))),
            (db) => _safeAdd(AudioLevelReceived(db)),
          );
        });
        _timer = Timer.periodic(
          _tickInterval,
          (_) => _safeAdd(const AudioTicked()),
        );
        emit(
          state.copyWith(
            recordingStatus: AudioRecordingStatus.recording,
            elapsed: Duration.zero,
            limitReached: false,
            clearError: true,
          ),
        );
      },
    );
  }

  Future<void> _stopRecording(
    Emitter<AudioState> emit, {
    bool limitReached = false,
  }) async {
    if (state.recordingStatus != AudioRecordingStatus.recording) return;
    emit(state.copyWith(recordingStatus: AudioRecordingStatus.stopping));
    final elapsed = _stopwatch.elapsed;
    await _stopCapture();
    final result = await _recorder.stop();
    final next = result.fold(
      (f) => state.copyWith(
        recordingStatus: AudioRecordingStatus.idle,
        errorMessage: _describe(f),
        clearLevel: true,
        elapsed: Duration.zero,
      ),
      (path) {
        if (isClosed) {
          unawaited(_deleteFiles([path]));
          return state;
        }
        return state.copyWith(
          recordingStatus: AudioRecordingStatus.idle,
          recordings: [...state.recordings, path],
          elapsed: elapsed,
          limitReached: limitReached,
          clearLevel: true,
          clearError: true,
        );
      },
    );
    if (!isClosed) emit(next);
  }

  void _onLevel(AudioLevelReceived event, Emitter<AudioState> emit) {
    if (!state.isRecording) return;
    emit(state.copyWith(levelDb: normalizeDb(event.db)));
  }

  Future<void> _onTick(AudioTicked event, Emitter<AudioState> emit) async {
    if (!state.isRecording) return;
    final elapsed = _stopwatch.elapsed;
    if (shouldStopRecording(elapsed, _limit)) {
      await _stopRecording(emit, limitReached: true);
      return;
    }
    emit(state.copyWith(elapsed: elapsed));
  }

  Future<void> _onPlay(
    AudioPlayRequested event,
    Emitter<AudioState> emit,
  ) async {
    if (!state.recordings.contains(event.path)) return;
    final result = await _player.play(event.path);
    result.fold(
      (f) => emit(
        state.copyWith(
          playerStatus: AudioPlayerStatus.idle,
          clearPlayingPath: true,
          errorMessage: _describe(f),
        ),
      ),
      (_) => emit(state.copyWith(playingPath: event.path, clearError: true)),
    );
  }

  Future<void> _onPause(
    AudioPauseRequested event,
    Emitter<AudioState> emit,
  ) async {
    final result = await _player.pause();
    result.fold(
      (f) => emit(state.copyWith(errorMessage: _describe(f))),
      (_) {},
    );
  }

  Future<void> _onPlaybackStop(
    AudioPlaybackStopRequested event,
    Emitter<AudioState> emit,
  ) async {
    final result = await _player.stop();
    result.fold(
      (f) => emit(state.copyWith(errorMessage: _describe(f))),
      (_) => emit(
        state.copyWith(
          playerStatus: AudioPlayerStatus.idle,
          clearPlayingPath: true,
        ),
      ),
    );
  }

  void _onPlayerStatus(
    AudioPlayerStatusReceived event,
    Emitter<AudioState> emit,
  ) {
    final idle =
        event.status == AudioPlayerStatus.idle ||
        event.status == AudioPlayerStatus.completed;
    emit(state.copyWith(playerStatus: event.status, clearPlayingPath: idle));
  }

  void _onError(AudioErrorReceived event, Emitter<AudioState> emit) {
    emit(state.copyWith(errorMessage: event.message));
  }

  String _describe(HardwareFailure f) => f.message;

  /// Detiene grabación y reproducción, libera recursos y borra los archivos
  /// en menos de 500 ms (Req. 9.12, 14.8).
  @override
  Future<void> close() async {
    _timer?.cancel();
    _timer = null;
    final paths = <String>[...state.recordings];
    final wasRecording = state.recordingStatus != AudioRecordingStatus.idle;
    final levelSub = _levelSub;
    final playerSub = _playerSub;
    _levelSub = null;
    _playerSub = null;

    Future<void> cleanup() async {
      unawaited(levelSub?.cancel());
      unawaited(playerSub?.cancel());
      await Future.wait<void>([
        () async {
          if (wasRecording) {
            final r = await _recorder.stop();
            r.fold((_) {}, paths.add);
          }
          await _recorder.dispose();
        }(),
        _player.dispose(),
      ]);
      await _deleteFiles(paths);
    }

    try {
      await cleanup().timeout(kAudioCloseBudget);
    } on Object {
      // El cierre no debe propagar errores ni superar el presupuesto.
    }
    return super.close();
  }
}
