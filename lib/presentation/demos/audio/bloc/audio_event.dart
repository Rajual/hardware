import 'package:equatable/equatable.dart';

import '../../../../domain/services/audio_player_service.dart';

sealed class AudioEvent extends Equatable {
  const AudioEvent();
  @override
  List<Object?> get props => [];
}

final class AudioRecordRequested extends AudioEvent {
  const AudioRecordRequested();
}

final class AudioStopRequested extends AudioEvent {
  const AudioStopRequested();
}

final class AudioPlayRequested extends AudioEvent {
  const AudioPlayRequested(this.path);
  final String path;
  @override
  List<Object?> get props => [path];
}

final class AudioPauseRequested extends AudioEvent {
  const AudioPauseRequested();
}

final class AudioPlaybackStopRequested extends AudioEvent {
  const AudioPlaybackStopRequested();
}

final class AudioLevelReceived extends AudioEvent {
  const AudioLevelReceived(this.db);
  final double db;
  @override
  List<Object?> get props => [db];
}

final class AudioTicked extends AudioEvent {
  const AudioTicked();
}

final class AudioPlayerStatusReceived extends AudioEvent {
  const AudioPlayerStatusReceived(this.status);
  final AudioPlayerStatus status;
  @override
  List<Object?> get props => [status];
}

final class AudioErrorReceived extends AudioEvent {
  const AudioErrorReceived(this.message);
  final String message;
  @override
  List<Object?> get props => [message];
}
