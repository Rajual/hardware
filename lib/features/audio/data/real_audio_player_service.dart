import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';

import '../domain/audio_player_service.dart';

/// Reproductor real con `audioplayers` (Req. 9.2, 9.3, 15.3).
class RealAudioPlayerService implements AudioPlayerService {
  RealAudioPlayerService({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  String? _loadedPath;
  PlayerState _last = PlayerState.stopped;

  static AudioPlayerStatus _map(PlayerState s) => switch (s) {
    PlayerState.playing => AudioPlayerStatus.playing,
    PlayerState.paused => AudioPlayerStatus.paused,
    PlayerState.completed => AudioPlayerStatus.completed,
    PlayerState.stopped || PlayerState.disposed => AudioPlayerStatus.idle,
  };

  @override
  Future<Result<void>> play(String path) => guard(() async {
    if (_last == PlayerState.paused && _loadedPath == path) {
      await _player.resume();
      return;
    }
    _loadedPath = path;
    final Source source = kIsWeb ? UrlSource(path) : DeviceFileSource(path);
    await _player.play(source);
  });

  @override
  Future<Result<void>> pause() => guard(_player.pause);

  @override
  Future<Result<void>> stop() => guard(_player.stop);

  @override
  Stream<Result<AudioPlayerStatus>> status() => guardStream(
    _player.onPlayerStateChanged.map((s) {
      _last = s;
      return _map(s);
    }),
  );

  @override
  Future<Result<void>> dispose() => guard(() async {
    try {
      await _player.stop();
    } finally {
      await _player.dispose();
    }
  });
}
