import 'package:equatable/equatable.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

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
