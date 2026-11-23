import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/permissions/permission_gateway.dart';
import 'package:hardware/core/permissions/permission_state.dart';
import 'package:permission_handler/permission_handler.dart';

import 'permission_mapping.dart';

/// Implementación real basada en `permission_handler`.
class RealPermissionGateway implements PermissionGateway {
  RealPermissionGateway({bool? isWeb, TargetPlatform? platform})
    : _isWeb = isWeb ?? kIsWeb,
      _platform = platform ?? defaultTargetPlatform;

  final bool _isWeb;
  final TargetPlatform _platform;

  Permission? _resolve(AppPermission p) =>
      pluginPermissionFor(p, isWeb: _isWeb, platform: _platform);

  @override
  Future<PermissionState> status(AppPermission p) async {
    final plugin = _resolve(p);
    if (plugin == null) return PermissionState.notRequired;
    try {
      return mapPermissionStatus(await plugin.status);
    } on Object {
      return PermissionState.notRequired;
    }
  }

  @override
  Future<PermissionState> request(AppPermission p) async {
    final plugin = _resolve(p);
    if (plugin == null) return PermissionState.notRequired;
    try {
      return mapPermissionStatus(await plugin.request());
    } on Object {
      return PermissionState.denied;
    }
  }

  @override
  Future<Result<void>> openSettings() async {
    if (_isWeb) {
      return left(const UnsupportedFailure('Ajustes no disponibles en Web'));
    }
    try {
      final opened = await openAppSettings();
      return opened
          ? right<HardwareFailure, void>(null)
          : left(const PermissionFailure('No se pudieron abrir los ajustes'));
    } on Object {
      return left(const UnsupportedFailure('Ajustes no disponibles'));
    }
  }
}
