import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../domain/audio_recorder_service.dart';

/// Intervalo de muestreo del nivel: 10 veces por segundo.
const Duration kAmplitudeInterval = Duration(milliseconds: 100);

/// Grabadora real con `record`.
///
/// Los archivos se crean solo en el directorio temporal de la aplicación.
class RealAudioRecorderService implements AudioRecorderService {
  RealAudioRecorderService({
    AudioRecorder? recorder,
    Future<String> Function()? tempPathProvider,
  }) : _recorder = recorder ?? AudioRecorder(),
       _tempPath = tempPathProvider ?? _defaultTempPath;

  final AudioRecorder _recorder;
  final Future<String> Function() _tempPath;

  static Future<String> _defaultTempPath() async {
    final ms = DateTime.now().millisecondsSinceEpoch;
    if (kIsWeb) {
      return 'audio_demo_$ms.webm';
    }
    final dir = await getTemporaryDirectory();
    return '${dir.path}/audio_demo_$ms.m4a';
  }

  @override
  Future<Result<void>> start() => guard(() async {
    if (await _recorder.isRecording()) {
      throw const DeviceBusyFailure('El micrófono ya está en uso');
    }
    final path = await _tempPath();
    const config = kIsWeb
        ? RecordConfig(encoder: AudioEncoder.opus)
        : RecordConfig();
    await _recorder.start(config, path: path);
  });

  @override
  Future<Result<String>> stop() => guard(() async {
    final path = await _recorder.stop();
    if (path == null || path.isEmpty) {
      throw const IoFailure('No se obtuvo el archivo grabado');
    }
    return path;
  });

  @override
  Stream<Result<double>> amplitude() => guardStream(
    _recorder.onAmplitudeChanged(kAmplitudeInterval).map((a) => a.current),
  );

  @override
  Future<Result<void>> dispose() => guard(() async {
    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
      }
    } finally {
      await _recorder.dispose();
    }
  });
}
