import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

abstract interface class StorageService {
  Future<Result<void>> write(String name, String content);
  Future<Result<String>> read(String name);
  Future<Result<List<String>>> list();

  /// Borra un archivo; cada resultado es independiente.
  Future<Result<void>> delete(String name);
}

/// Borra todos los archivos de la demo usando [service] y genera un [DeletionReport].
Future<DeletionReport> deleteStorageData(StorageService service) async {
  try {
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
      failed: ['storage'],
    );
  }
}
