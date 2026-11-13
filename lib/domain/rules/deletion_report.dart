import 'package:equatable/equatable.dart';

enum DeletionStatus { complete, incomplete }

/// Resultado del borrado de un archivo.
class DeletionResult extends Equatable {
  const DeletionResult({required this.path, required this.success});

  final String path;
  final bool success;

  @override
  List<Object?> get props => [path, success];
}

/// Informe de borrado de datos (Requisitos 14.9, 14.10).
class DeletionReport extends Equatable {
  const DeletionReport({
    required this.status,
    required this.attempted,
    required this.failed,
  });

  final DeletionStatus status;

  /// Archivos cuyo borrado se intentó (todos, aunque alguno falle).
  final int attempted;

  /// Rutas cuyo borrado falló.
  final List<String> failed;

  @override
  List<Object?> get props => [status, attempted, failed];
}

/// `incomplete` si y solo si al menos un borrado falló.
DeletionReport deletionReport(Iterable<DeletionResult> results) {
  final list = results.toList(growable: false);
  final failed = [
    for (final r in list)
      if (!r.success) r.path,
  ];
  return DeletionReport(
    status: failed.isEmpty
        ? DeletionStatus.complete
        : DeletionStatus.incomplete,
    attempted: list.length,
    failed: failed,
  );
}
