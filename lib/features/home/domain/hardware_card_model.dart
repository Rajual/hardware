import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

class HardwareCardModel extends Equatable {
  const HardwareCardModel({
    required this.id,
    required this.name,
    required this.availability,
    required this.permission,
    this.error,
    this.hardwareInfo,
    this.blockedReason,
  });

  final ComponentId id;
  final String name;
  final Availability availability;
  final PermissionState permission;
  final String? error;

  /// Información veraz del sensor o subsistema físico detectado en el móvil.
  final String? hardwareInfo;

  /// Motivo específico cuando el componente no existe o no puede probarse.
  final String? blockedReason;

  @override
  List<Object?> get props => [
    id,
    name,
    availability,
    permission,
    error,
    hardwareInfo,
    blockedReason,
  ];
}
