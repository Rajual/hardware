import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/features/audio/presentation/bloc/audio_bloc.dart';

import '../../../support/mocks/mock_audio_services.dart';

void main() {
  late List<String> deleted;
  Future<DeletionReport> deleter(Iterable<String> paths) async {
    deleted.addAll(paths);
    return deletionReport([
      for (final p in paths) DeletionResult(path: p, success: true),
    ]);
  }

  setUp(() => deleted = []);

  test('graba, emite dB normalizados y detiene al llegar al límite', () async {
    final bloc = AudioBloc(
      recorder: MockAudioRecorderService(
        interval: const Duration(milliseconds: 20),
      ),
      player: MockAudioPlayerService(),
      deleteFiles: deleter,
      limit: const Duration(milliseconds: 300),
      tickInterval: const Duration(milliseconds: 50),
    );
    bloc.add(const AudioRecordRequested());
    await Future<void>.delayed(const Duration(milliseconds: 150));
    expect(bloc.state.isRecording, isTrue);
    expect(bloc.state.levelDb, isNotNull);
    expect(bloc.state.levelDb, inInclusiveRange(-160, 0));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(bloc.state.isRecording, isFalse);
    expect(bloc.state.limitReached, isTrue);
    expect(bloc.state.recordings, hasLength(1));
    await bloc.close();
    expect(deleted, bloc.state.recordings);
  });

  test(
    'cerrar durante la grabación libera y borra en menos de 500 ms',
    () async {
      final bloc = AudioBloc(
        recorder: MockAudioRecorderService(),
        player: MockAudioPlayerService(),
        deleteFiles: deleter,
      );
      bloc.add(const AudioRecordRequested());
      await Future<void>.delayed(const Duration(milliseconds: 100));
      final sw = Stopwatch()..start();
      await bloc.close();
      expect(sw.elapsedMilliseconds, lessThan(500));
      expect(deleted, hasLength(1));
    },
  );
}
