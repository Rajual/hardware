import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
// `NetworkInfo` también existe en el dominio: se importa con prefijo.
import 'package:network_info_plus/network_info_plus.dart' as nip;

import '../domain/network_service.dart';
import 'web_network_probe_bridge.dart';

typedef ConnectivityChecker = Future<List<ConnectivityResult>> Function();
typedef ConnectivityStream = Stream<List<ConnectivityResult>> Function();
typedef WifiValueReader = Future<String?> Function();

/// Servicio de red real con `connectivity_plus` y `network_info_plus`
///. SSID e IP nunca se escriben en registros.
class RealNetworkService implements NetworkService {
  RealNetworkService({
    PermissionGateway? permissions,
    ConnectivityChecker? check,
    ConnectivityStream? changes,
    WifiValueReader? readSsid,
    WifiValueReader? readIp,
  }) : _permissions = permissions,
       _check = check ?? Connectivity().checkConnectivity,
       _changes = changes ?? (() => Connectivity().onConnectivityChanged),
       _readSsid = readSsid ?? nip.NetworkInfo().getWifiName,
       _readIp = readIp ?? nip.NetworkInfo().getWifiIP;

  final PermissionGateway? _permissions;
  final ConnectivityChecker _check;
  final ConnectivityStream _changes;
  final WifiValueReader _readSsid;
  final WifiValueReader _readIp;

  @override
  Future<Result<NetworkInfo>> current() => guard(() async {
    final results = await _check();
    return _build(results);
  });

  @override
  Stream<Result<NetworkInfo>> watch() async* {
    try {
      await for (final results in _changes()) {
        yield await guard(() => _build(results));
      }
    } on Object catch (e) {
      yield left(mapExceptionToFailure(e));
    }
  }

  Future<NetworkInfo> _build(List<ConnectivityResult> results) async {
    final kinds = mapConnectivity(results);
    if (kinds.contains(NetworkKind.none)) {
      return NetworkInfo(kinds: kinds);
    }
    String? ssid;
    String? ip;
    SsidUnavailableCause? cause;
    if (kinds.contains(NetworkKind.wifi)) {
      ssid = await _safe(_readSsid);
      ip = await _safe(_readIp);
      if (ssid == null) cause = await _causeForMissingSsid();
    } else {
      cause = SsidUnavailableCause.platformRestriction;
    }
    final webMetrics = readWebNetworkMetrics();
    return NetworkInfo(
      kinds: kinds,
      ssid: ssid,
      ipAddress: ip,
      ssidCause: cause,
      effectiveType: webMetrics.effectiveType,
      downlinkMbps: webMetrics.downlinkMbps,
      rttMs: webMetrics.rttMs,
    );
  }

  Future<String?> _safe(WifiValueReader reader) async {
    try {
      final value = await reader().timeout(const Duration(seconds: 2));
      if (value == null || value.isEmpty) return null;
      return value;
    } on Object {
      return null;
    }
  }

  Future<SsidUnavailableCause> _causeForMissingSsid() async {
    final gateway = _permissions;
    if (gateway == null) return SsidUnavailableCause.platformRestriction;
    try {
      final s = await gateway.status(AppPermission.locationWhenInUse);
      return switch (s) {
        PermissionState.granted ||
        PermissionState.notRequired ||
        PermissionState.limited => SsidUnavailableCause.platformRestriction,
        _ => SsidUnavailableCause.locationPermission,
      };
    } on Object {
      return SsidUnavailableCause.platformRestriction;
    }
  }
}

/// Traduce los resultados de `connectivity_plus` al dominio.
Set<NetworkKind> mapConnectivity(List<ConnectivityResult> results) {
  final kinds = <NetworkKind>{};
  for (final r in results) {
    switch (r) {
      case ConnectivityResult.wifi:
        kinds.add(NetworkKind.wifi);
      case ConnectivityResult.mobile:
        kinds.add(NetworkKind.mobile);
      case ConnectivityResult.ethernet:
        kinds.add(NetworkKind.ethernet);
      case ConnectivityResult.bluetooth:
        kinds.add(NetworkKind.bluetooth);
      case ConnectivityResult.vpn:
        kinds.add(NetworkKind.vpn);
      case ConnectivityResult.other:
      case ConnectivityResult.satellite:
        kinds.add(NetworkKind.other);
      case ConnectivityResult.none:
        break;
    }
  }
  return kinds.isEmpty ? {NetworkKind.none} : kinds;
}
