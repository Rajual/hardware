import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';

import '../data/audio/audio_temp_files.dart';
import '../data/system/real_storage_service.dart';
import '../domain/rules/deletion_report.dart';
import '../domain/services/storage_service.dart';
import '../presentation/debug_permissions/bloc/permissions_debug_cubit.dart';

/// Borradores de los datos de las demos para "Borrar datos de la demo"
/// (Req. 14.8, 14.9, 14.10). Ninguno lanza: siempre devuelven un informe.
List<DemoDataDeleter> buildDemoDataDeleters(GetIt locator) => [
  const DemoDataDeleter(name: 'Audio temporal', delete: _deleteTempAudio),
  DemoDataDeleter(
    name: 'Almacenamiento (documentos)',
    delete: () => _deleteAll(() => locator<StorageService>()),
  ),
  if (!kIsWeb)
    DemoDataDeleter(
      name: 'Almacenamiento (temporal)',
      delete: () => _deleteAll(RealStorageService.temporary),
    ),
];

Future<DeletionReport> _deleteTempAudio() async {
  if (kIsWeb) return deletionReport(const []);
  try {
    final dir = await getTemporaryDirectory();
    final paths = <String>[];
    await for (final e in dir.list(followLinks: false)) {
      final name = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
      if (e is File && name.startsWith('audio_demo_')) paths.add(e.path);
    }
    return await deleteAudioFiles(paths);
  } on Object {
    return const DeletionReport(
      status: DeletionStatus.incomplete,
      attempted: 1,
      failed: ['audio_temporal'],
    );
  }
}

Future<DeletionReport> _deleteAll(StorageService Function() create) async {
  try {
    final service = create();
    final listed = await service.list();
    final names = listed.getOrElse((_) => const <String>[]);
    final results = <DeletionResult>[
      if (listed.isLeft())
        const DeletionResult(path: 'listado', success: false),
    ];
    for (final name in names) {
      final r = await service.delete(name);
      results.add(DeletionResult(path: name, success: r.isRight()));
    }
    return deletionReport(results);
  } on Object {
    return const DeletionReport(
      status: DeletionStatus.incomplete,
      attempted: 1,
      failed: ['almacenamiento'],
    );
  }
}
