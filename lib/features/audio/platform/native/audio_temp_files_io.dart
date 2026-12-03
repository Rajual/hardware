import 'dart:io';

import 'package:hardware/core/foundation/feature_manifest.dart';

/// Borra los archivos de audio generados por la demo en plataformas IO.
Future<DeletionReport> deleteAudioFiles(Iterable<String> paths) async {
  final results = <DeletionResult>[];
  for (final path in paths) {
    var ok = true;
    if (!path.startsWith('mock://')) {
      try {
        final file = File(path);
        if (file.existsSync()) {
          await file.delete();
        }
      } on Object {
        ok = false;
      }
    }
    results.add(DeletionResult(path: path, success: ok));
  }
  return deletionReport(results);
}
