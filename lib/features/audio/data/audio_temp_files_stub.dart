import 'package:hardware/core/foundation/feature_manifest.dart';

/// En Web o entornos sin sistema de archivos, los recursos temporales se
/// consideran limpiados sin invocar `dart:io`.
Future<DeletionReport> deleteAudioFiles(Iterable<String> paths) async =>
    deletionReport([
      for (final path in paths) DeletionResult(path: path, success: true),
    ]);
