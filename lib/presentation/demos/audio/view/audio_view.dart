import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/services/audio_player_service.dart';
import '../../../../domain/services/audio_recorder_service.dart';
import '../../../../domain/services/permission_gateway.dart';
import '../../../permissions/permission_flow_gate.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
import '../bloc/audio_bloc.dart';

/// Textos en español de la demo de audio.
abstract final class AudioStrings {
  static const String title = 'Audio';
  static const String permissionReason =
      'Necesitamos acceder al micrófono para grabar audio en esta demo. '
      'Las grabaciones se guardan solo en el almacenamiento temporal y se '
      'eliminan al cerrar la demo.';
  static const String record = 'Grabar';
  static const String stop = 'Detener';
  static const String play = 'Reproducir';
  static const String pause = 'Pausar';
  static const String stopPlayback = 'Detener reproducción';
  static const String level = 'Nivel';
  static const String noLevel = '-- dB';
  static const String limitReached =
      'Se alcanzó el límite de grabación de 5 minutos.';
  static const String noRecordings = 'Aún no hay grabaciones.';
  static const String recordings = 'Grabaciones';

  static String db(double v) => '${v.toStringAsFixed(1)} dB';

  static String status(AudioPlayerStatus s) => switch (s) {
    AudioPlayerStatus.playing => 'Reproduciendo',
    AudioPlayerStatus.paused => 'En pausa',
    AudioPlayerStatus.idle || AudioPlayerStatus.completed => 'Detenido',
  };

  static String elapsed(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}

/// Página de la demo de audio: crea el [AudioBloc] y aplica el flujo de
/// permisos del micrófono (Req. 9.4, 12). Al cerrarse, el bloc detiene y
/// libera todo y borra los archivos (Req. 9.12, 14.8).
class AudioDemoPage extends StatelessWidget {
  const AudioDemoPage({
    required this.recorder,
    required this.player,
    required this.gateway,
    required this.deleteFiles,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  final AudioRecorderService recorder;
  final AudioPlayerService player;
  final PermissionGateway gateway;
  final AudioFilesDeleter deleteFiles;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AudioBloc>(
      create: (_) => AudioBloc(
        recorder: recorder,
        player: player,
        deleteFiles: deleteFiles,
      ),
      child: AudioView(
        gateway: gateway,
        onOpenTheory: onOpenTheory,
        onBack: onBack,
      ),
    );
  }
}

/// Vista de la demo de audio. Requiere un [AudioBloc] en el árbol.
class AudioView extends StatelessWidget {
  const AudioView({
    required this.gateway,
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  /// Coordinador de ciclo de vida (Req. 13.1-13.4); `null` lo desactiva.
  final LifecycleCoordinator? coordinator;

  final PermissionGateway gateway;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  static bool _audioActive(AudioBloc b) =>
      b.state.isRecording || b.state.playerStatus == AudioPlayerStatus.playing;

  /// En segundo plano: una grabación se detiene y guarda (no es reanudable) y
  /// una reproducción se pausa y se reanuda al volver.
  DemoLifecycleBinding _lifecycle(AudioBloc bloc) =>
      DemoLifecycleBinding.forBloc(
        coordinator: coordinator,
        name: AudioStrings.title,
        bloc: bloc,
        isActive: (s) =>
            s.isRecording || s.playerStatus == AudioPlayerStatus.playing,
        pause: () {
          final s = bloc.state;
          if (s.isRecording) bloc.add(const AudioStopRequested());
          if (s.playerStatus == AudioPlayerStatus.playing) {
            bloc.add(const AudioPauseRequested());
          }
        },
        resume: () {
          final s = bloc.state;
          final path = s.playingPath;
          if (s.playerStatus == AudioPlayerStatus.paused && path != null) {
            bloc.add(AudioPlayRequested(path));
          }
        },
        errorOf: (s) => null,
      );

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: AudioStrings.title,
      onOpenTheory: onOpenTheory,
      onBack: onBack,
      subscriptionActive: context.select<AudioBloc, bool>(_audioActive),
      lifecycle: _lifecycle(context.read<AudioBloc>()),
      body: PermissionFlowGate(
        gateway: gateway,
        permission: AppPermission.microphone,
        reason: AudioStrings.permissionReason,
        onReturnToMenu: onBack,
        builder: (context, _) => const _AudioBody(),
      ),
    );
  }
}

class _AudioBody extends StatelessWidget {
  const _AudioBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioBloc, AudioState>(
      builder: (context, state) {
        final bloc = context.read<AudioBloc>();
        final scheme = Theme.of(context).colorScheme;
        final busy = state.recordingStatus == AudioRecordingStatus.stopping;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.errorMessage != null)
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  color: scheme.errorContainer,
                  child: Text(
                    state.errorMessage!,
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                ),
              ),
            if (state.limitReached)
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(top: 8),
                  color: scheme.secondaryContainer,
                  child: Text(
                    AudioStrings.limitReached,
                    style: TextStyle(color: scheme.onSecondaryContainer),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              label:
                  '${AudioStrings.level}: ${state.levelDb == null ? AudioStrings.noLevel : AudioStrings.db(state.levelDb!)}',
              excludeSemantics: true,
              child: Column(
                children: [
                  Text(
                    state.levelDb == null
                        ? AudioStrings.noLevel
                        : AudioStrings.db(state.levelDb!),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: state.levelDb == null
                        ? 0
                        : (state.levelDb! + 160) / 160,
                  ),
                  const SizedBox(height: 8),
                  Text(AudioStrings.elapsed(state.elapsed)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: state.isRecording
                  ? FilledButton.icon(
                      onPressed: () => bloc.add(const AudioStopRequested()),
                      icon: const Icon(Icons.stop),
                      label: const Text(AudioStrings.stop),
                    )
                  : FilledButton.icon(
                      onPressed: busy
                          ? null
                          : () => bloc.add(const AudioRecordRequested()),
                      icon: const Icon(Icons.mic),
                      label: const Text(AudioStrings.record),
                    ),
            ),
            const SizedBox(height: 24),
            Text(
              '${AudioStrings.recordings} · '
              '${AudioStrings.status(state.playerStatus)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (state.recordings.isEmpty)
              const Text(AudioStrings.noRecordings)
            else
              for (var i = 0; i < state.recordings.length; i++)
                _RecordingTile(
                  index: i + 1,
                  path: state.recordings[i],
                  state: state,
                ),
          ],
        );
      },
    );
  }
}

class _RecordingTile extends StatelessWidget {
  const _RecordingTile({
    required this.index,
    required this.path,
    required this.state,
  });

  final int index;
  final String path;
  final AudioState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AudioBloc>();
    final current = state.playingPath == path;
    final playing = current && state.playerStatus == AudioPlayerStatus.playing;
    return Card(
      child: Row(
        children: [
          const SizedBox(width: 16),
          Expanded(child: Text('Grabación $index')),
          IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            tooltip: playing ? AudioStrings.pause : AudioStrings.play,
            icon: Icon(playing ? Icons.pause : Icons.play_arrow),
            onPressed: state.isRecording
                ? null
                : () => bloc.add(
                    playing
                        ? const AudioPauseRequested()
                        : AudioPlayRequested(path),
                  ),
          ),
          IconButton(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            tooltip: AudioStrings.stopPlayback,
            icon: const Icon(Icons.stop),
            onPressed: current
                ? () => bloc.add(const AudioPlaybackStopRequested())
                : null,
          ),
        ],
      ),
    );
  }
}
