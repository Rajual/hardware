import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/feature/deletion_report.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/permission_state.dart';

/// Borra un grupo de datos de la demo (archivos temporales, caché, etc.).
/// Debe devolver un informe y no lanzar (Req. 14.8, 14.9).
typedef DemoDataDeleterCallback = Future<DeletionReport> Function();

/// Borrador inyectable de datos de una demo.
class DemoDataDeleter {
  const DemoDataDeleter({required this.name, required this.delete});

  final String name;
  final DemoDataDeleterCallback delete;
}

enum DeletionPhase { idle, running, complete, incomplete }

class PermissionsDebugState extends Equatable {
  const PermissionsDebugState({
    this.loading = true,
    this.permissions = const {},
    this.phase = DeletionPhase.idle,
    this.attempted = 0,
    this.failed = const [],
  });

  final bool loading;
  final Map<AppPermission, PermissionState> permissions;
  final DeletionPhase phase;
  final int attempted;
  final List<String> failed;

  PermissionsDebugState copyWith({
    bool? loading,
    Map<AppPermission, PermissionState>? permissions,
    DeletionPhase? phase,
    int? attempted,
    List<String>? failed,
  }) => PermissionsDebugState(
    loading: loading ?? this.loading,
    permissions: permissions ?? this.permissions,
    phase: phase ?? this.phase,
    attempted: attempted ?? this.attempted,
    failed: failed ?? this.failed,
  );

  @override
  List<Object?> get props => [loading, permissions, phase, attempted, failed];
}

/// Cubit de la pantalla de depuración de permisos y borrado de datos
/// (Req. 12.12, 14.8, 14.9, 14.10).
class PermissionsDebugCubit extends Cubit<PermissionsDebugState> {
  PermissionsDebugCubit({
    required PermissionGateway gateway,
    required List<DemoDataDeleter> deleters,
  }) : _gateway = gateway,
       _deleters = List.unmodifiable(deleters),
       super(const PermissionsDebugState());

  final PermissionGateway _gateway;
  final List<DemoDataDeleter> _deleters;

  /// Deleters con borrado pendiente tras un intento incompleto.
  List<DemoDataDeleter>? _pending;

  Future<void> loadPermissions() async {
    final result = <AppPermission, PermissionState>{};
    for (final p in AppPermission.values) {
      try {
        result[p] = await _gateway.status(p);
      } on Object {
        result[p] = PermissionState.denied;
      }
    }
    if (isClosed) return;
    emit(state.copyWith(loading: false, permissions: result));
  }

  /// Borra los datos de todas las demos, intentándolo con todos los
  /// borradores aunque alguno falle.
  Future<void> deleteDemoData() => _run(_deleters);

  /// Reintenta solo los borradores que fallaron (Req. 14.10).
  Future<void> retryDeletion() => _run(_pending ?? _deleters);

  Future<void> _run(List<DemoDataDeleter> targets) async {
    if (state.phase == DeletionPhase.running) return;
    emit(state.copyWith(phase: DeletionPhase.running));
    final results = <DeletionResult>[];
    final stillPending = <DemoDataDeleter>[];
    for (final d in targets) {
      DeletionReport report;
      try {
        report = await d.delete();
      } on Object {
        report = DeletionReport(
          status: DeletionStatus.incomplete,
          attempted: 1,
          failed: [d.name],
        );
      }
      final failedCount = report.failed.length;
      for (var i = 0; i < report.attempted - failedCount; i++) {
        results.add(DeletionResult(path: '${d.name}#$i', success: true));
      }
      for (final f in report.failed) {
        results.add(DeletionResult(path: f, success: false));
      }
      if (report.status == DeletionStatus.incomplete) stillPending.add(d);
    }
    final total = deletionReport(results);
    _pending = stillPending;
    if (isClosed) return;
    emit(
      state.copyWith(
        phase: total.status == DeletionStatus.complete
            ? DeletionPhase.complete
            : DeletionPhase.incomplete,
        attempted: total.attempted,
        failed: total.failed,
      ),
    );
  }
}
