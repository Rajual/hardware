import 'package:equatable/equatable.dart';

import 'availability.dart';
import 'component_id.dart';
import 'permission_state.dart';

class HardwareCardModel extends Equatable {
  const HardwareCardModel({
    required this.id,
    required this.name,
    required this.availability,
    required this.permission,
    this.error,
  });

  final ComponentId id;
  final String name;
  final Availability availability;
  final PermissionState permission;
  final String? error;

  @override
  List<Object?> get props => [id, name, availability, permission, error];
}
