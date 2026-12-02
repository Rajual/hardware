import 'package:hardware/core/foundation/hardware_failure.dart';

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

enum PermissionState {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  notRequired,
}
