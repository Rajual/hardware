import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/permissions/permission_state.dart';

/// Permisos del dominio, independientes del plugin.
enum AppPermission {
  camera,
  microphone,
  locationWhenInUse,
  bluetoothScan,
  bluetoothConnect,
  nfc,
  biometrics,
  storage,
  notifications,
}

abstract interface class PermissionGateway {
  Future<PermissionState> status(AppPermission p);
  Future<PermissionState> request(AppPermission p);
  Future<Result<void>> openSettings();
}
