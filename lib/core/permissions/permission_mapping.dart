import 'package:flutter/foundation.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/permission_state.dart';
import 'package:permission_handler/permission_handler.dart';

/// Mapeo total de `PermissionStatus` (plugin) a `PermissionState` (dominio).
PermissionState mapPermissionStatus(PermissionStatus status) {
  switch (status) {
    case PermissionStatus.granted:
    case PermissionStatus.provisional:
      return PermissionState.granted;
    case PermissionStatus.denied:
      return PermissionState.denied;
    case PermissionStatus.permanentlyDenied:
      return PermissionState.permanentlyDenied;
    case PermissionStatus.restricted:
      return PermissionState.restricted;
    case PermissionStatus.limited:
      return PermissionState.limited;
  }
}

/// Etiqueta de texto distinta por estado (no depende solo del color).
String permissionStateLabel(PermissionState state) {
  switch (state) {
    case PermissionState.granted:
      return 'Permiso concedido';
    case PermissionState.denied:
      return 'Permiso denegado';
    case PermissionState.permanentlyDenied:
      return 'Permiso denegado permanentemente';
    case PermissionState.restricted:
      return 'Permiso restringido por el sistema';
    case PermissionState.limited:
      return 'Permiso limitado';
    case PermissionState.notRequired:
      return 'Permiso no requerido';
  }
}

/// Resuelve el permiso del plugin para una plataforma, o `null` si no está
/// gestionado por `permission_handler` (Web, escritorio, NFC, biometría...).
Permission? pluginPermissionFor(
  AppPermission permission, {
  required bool isWeb,
  required TargetPlatform platform,
}) {
  if (isWeb) return null;
  final isAndroid = platform == TargetPlatform.android;
  final isIos = platform == TargetPlatform.iOS;
  if (!isAndroid && !isIos) return null;

  switch (permission) {
    case AppPermission.camera:
      return Permission.camera;
    case AppPermission.microphone:
      return Permission.microphone;
    case AppPermission.locationWhenInUse:
      return Permission.locationWhenInUse;
    case AppPermission.bluetoothScan:
      return isAndroid ? Permission.bluetoothScan : Permission.bluetooth;
    case AppPermission.bluetoothConnect:
      return isAndroid ? Permission.bluetoothConnect : Permission.bluetooth;
    case AppPermission.notifications:
      return Permission.notification;
    case AppPermission.storage:
      return isAndroid ? Permission.storage : null;
    case AppPermission.nfc:
    case AppPermission.biometrics:
      return null;
  }
}
