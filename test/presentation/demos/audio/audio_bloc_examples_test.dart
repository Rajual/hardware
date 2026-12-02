import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';
import 'package:hardware/features/audio/domain/audio_player_service.dart';
import 'package:hardware/features/audio/domain/audio_recorder_service.dart';
import 'package:hardware/features/audio/presentation/bloc/audio_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockRecorder extends Mock implements AudioRecorderService {}

class _MockPlayer extends Mock implements AudioPlayerService {}

Result<void> _ok() => const Right(null);

void main() {
  late _MockRecorder recorder;
  late _MockPlayer player;
  late StreamController<Result<double>> levels;
  late List<String> deleted;

  Future<DeletionReport> deleter(Iterable<String> paths) async {
    deleted.addAll(paths);
    return deletionReport([
      for (final p in paths) DeletionResult(path: p, success: true),
    ]);
  }

  AudioBloc build({
    Duration limit = kAudioRecordingLimit,
    Duration tick = const Duration(milliseconds: 20),
  }) => AudioBloc(
    recorder: recorder,
    player: player,
    deleteFiles: deleter,
    limit: limit,
    tickInterval: tick,
  );

  setUp(() {
    recorder = _MockRecorder();
    player = _MockPlayer();
    levels = StreamController<Result<double>>.broadcast();
    deleted = [];
    when(() => recorder.start()).thenAnswer((_) async => _ok());
    when(() => recorder.stop()).thenAnswer((_) async => const Right('/tmp/a.m4a'));
    when(() => recorder.amplitude()).thenAnswer((_) => levels.stream);
    when(() => recorder.dispose()).thenAnswer((_) async => _ok());
    when(() => player.status()).thenAnswer((_) => const Stream.empty());
    when(() => player.dispose()).thenAnswer((_) async => _ok());
  });

  tearDown(() => levels.close());

  test('el límite de grabación es de 5 minutos (Req. 9.6)', () {
    expect(kAudioRecordingLimit, const Duration(minutes: 5));
    expect(shouldStopRecording(const Duration(minutes: 4, seconds: 59),
        kAudioRecordingLimit), isFalse);
    expect(shouldStopRecording(const Duration(minutes: 5),
        kAudioRecordingLimit), isTrue);
  });

  group('grabación', () {
    test('éxito: graba y publica el nivel en dB normalizado (Req. 9.5)',
        () async {
      final bloc = build();
      bloc.add(const AudioRecordRequested());
      await pumpEventQueue();
      expect(bloc.state.isRecording, isTrue);

      levels.add(const Right(-200));
      await pumpEventQueue();
      expect(bloc.state.levelDb, -160);

      levels.add(const Right(-42.5));
      await pumpEventQueue();
      expect(bloc.state.levelDb, -42.5);

      bloc.add(const AudioStopRequested());
      await pumpEventQueue();
      expect(bloc.state.isRecording, isFalse);
      expect(bloc.state.recordings, ['/tmp/a.m4a']);
      expect(bloc.state.limitReached, isFalse);
      await bloc.close();
    });

    test('fallo tipado al iniciar: permiso denegado deja el estado en reposo',
        () async {
      when(() => recorder.start()).thenAnswer(
        (_) async => const Left(PermissionFailure('Micrófono denegado')),
      );
      final bloc = build();
      bloc.add(const AudioRecordRequested());
      await pumpEventQueue();
      expect(bloc.state.recordingStatus, AudioRecordingStatus.idle);
      expect(bloc.state.errorMessage, 'Micrófono denegado');
      expect(bloc.state.recordings, isEmpty);
      await bloc.close();
    });

    test('fallo tipado al detener: no guarda la grabación', () async {
      when(() => recorder.stop())
          .thenAnswer((_) async => const Left(IoFailure('Error de E/S')));
      final bloc = build();
      bloc.add(const AudioRecordRequested());
      await pumpEventQueue();
      bloc.add(const AudioStopRequested());
      await pumpEventQueue();
      expect(bloc.state.errorMessage, 'Error de E/S');
      expect(bloc.state.recordings, isEmpty);
      await bloc.close();
    });

    test('al alcanzar el límite se detiene y avisa (Req. 9.6)', () async {
      final bloc = build(
        limit: const Duration(milliseconds: 120),
      );
      bloc.add(const AudioRecordRequested());
      await bloc.stream.firstWhere((s) => s.limitReached);
      expect(bloc.state.isRecording, isFalse);
      expect(bloc.state.recordings, hasLength(1));
      verify(() => recorder.stop()).called(1);
      await bloc.close();
    });

    test('un error en el flujo de amplitud se muestra sin detener nada',
        () async {
      final bloc = build();
      bloc.add(const AudioRecordRequested());
      await pumpEventQueue();
      levels.add(const Left(UnknownFailure('Lectura fallida')));
      await pumpEventQueue();
      expect(bloc.state.errorMessage, 'Lectura fallida');
      expect(bloc.state.isRecording, isTrue);
      await bloc.close();
    });
  });

  group('reproducción', () {
    Future<AudioBloc> withRecording() async {
      final bloc = build();
      bloc.add(const AudioRecordRequested());
      await pumpEventQueue();
      bloc.add(const AudioStopRequested());
      await pumpEventQueue();
      return bloc;
    }

    test('éxito: reproduce una grabación guardada', () async {
      when(() => player.play(any())).thenAnswer((_) async => _ok());
      final bloc = await withRecording();
      bloc.add(const AudioPlayRequested('/tmp/a.m4a'));
      await pumpEventQueue();
      expect(bloc.state.playingPath, '/tmp/a.m4a');
      await bloc.close();
    });

    test('ruta desconocida se ignora', () async {
      final bloc = await withRecording();
      bloc.add(const AudioPlayRequested('/otra.m4a'));
      await pumpEventQueue();
      verifyNever(() => player.play(any()));
      await bloc.close();
    });

    test('fallo tipado: error de reproducción', () async {
      when(() => player.play(any())).thenAnswer(
        (_) async => const Left(UnsupportedFailure('Formato no soportado')),
      );
      final bloc = await withRecording();
      bloc.add(const AudioPlayRequested('/tmp/a.m4a'));
      await pumpEventQueue();
      expect(bloc.state.playingPath, isNull);
      expect(bloc.state.errorMessage, 'Formato no soportado');
      await bloc.close();
    });
  });

  test('cerrar borra las grabaciones y libera recursos (Req. 14.8)', () async {
    final bloc = build();
    bloc.add(const AudioRecordRequested());
    await pumpEventQueue();
    bloc.add(const AudioStopRequested());
    await pumpEventQueue();
    await bloc.close();
    expect(deleted, ['/tmp/a.m4a']);
    verify(() => recorder.dispose()).called(1);
    verify(() => player.dispose()).called(1);
  });
}
