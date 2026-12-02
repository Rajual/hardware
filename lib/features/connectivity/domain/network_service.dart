import 'package:hardware/core/foundation/hardware_failure.dart';

enum NetworkKind { wifi, mobile, ethernet, bluetooth, vpn, other, none }

/// Causa por la que el SSID no está disponible (Req. 8.3).
enum SsidUnavailableCause {
  /// Permiso de ubicación no concedido.
  locationPermission,

  /// Restricción de la plataforma (Web, escritorio, sin Wi-Fi, etc.).
  platformRestriction,
}

class NetworkInfo {
  const NetworkInfo({
    required this.kinds,
    this.ssid,
    this.ipAddress,
    this.ssidCause,
  });
  final Set<NetworkKind> kinds;

  /// Dato sensible: enmascarar en registros.
  final String? ssid;

  /// Dato sensible: enmascarar en registros.
  final String? ipAddress;

  /// Motivo por el que [ssid] es nulo; `null` si no aplica.
  final SsidUnavailableCause? ssidCause;
}

abstract interface class NetworkService {
  Future<Result<NetworkInfo>> current();
  Stream<Result<NetworkInfo>> watch();
}
