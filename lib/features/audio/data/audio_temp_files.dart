import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:hardware/core/foundation/feature_manifest.dart';

/// Borra los archivos de audio generados por la demo (Req. 14.7, 14.8).
///
/// Intenta borrar todos aunque alguno falle. Un archivo inexistente (o una
/// ruta simulada / Web) cuenta como borrado correcto. Nunca lanza.
Future<DeletionReport> deleteAudioFiles(Iterable<String> paths) async {
  final results = <DeletionResult>[];
  for (final path in paths) {
    var ok = true;
    if (!kIsWeb && !path.startsWith('mock://')) {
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
