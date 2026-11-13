import 'package:equatable/equatable.dart';

import '../../../../domain/services/audio_player_service.dart';

enum AudioRecordingStatus { idle, recording, stopping }

class AudioState extends Equatable {
  const AudioState({
    this.recordingStatus = AudioRecordingStatus.idle,
    this.playerStatus = AudioPlayerStatus.idle,
    this.levelDb,
    this.elapsed = Duration.zero,
    this.recordings = const [],
    this.playingPath,
    this.errorMessage,
    this.limitReached = false,
  });

  final AudioRecordingStatus recordingStatus;
  final AudioPlayerStatus playerStatus;

  /// Último nivel en dB, en [-160, 0] con 1 decimal.
  final double? levelDb;
  final Duration elapsed;

  /// Rutas de las grabaciones guardadas (directorio temporal).
  final List<String> recordings;
  final String? playingPath;
  final String? errorMessage;
  final bool limitReached;

  bool get isRecording => recordingStatus == AudioRecordingStatus.recording;

  AudioState copyWith({
    AudioRecordingStatus? recordingStatus,
    AudioPlayerStatus? playerStatus,
    double? levelDb,
    bool clearLevel = false,
    Duration? elapsed,
    List<String>? recordings,
    String? playingPath,
    bool clearPlayingPath = false,
    String? errorMessage,
    bool clearError = false,
    bool? limitReached,
  }) {
    return AudioState(
      recordingStatus: recordingStatus ?? this.recordingStatus,
      playerStatus: playerStatus ?? this.playerStatus,
      levelDb: clearLevel ? null : (levelDb ?? this.levelDb),
      elapsed: elapsed ?? this.elapsed,
      recordings: recordings ?? this.recordings,
      playingPath: clearPlayingPath ? null : (playingPath ?? this.playingPath),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      limitReached: limitReached ?? this.limitReached,
    );
  }

  @override
  List<Object?> get props => [
    recordingStatus,
    playerStatus,
    levelDb,
    elapsed,
    recordings,
    playingPath,
    errorMessage,
    limitReached,
  ];
}
