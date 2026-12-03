import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external JSObject get _navigator;

/// Métricas de enlace expuestas por `navigator.connection` en navegadores.
({String? effectiveType, double? downlinkMbps, int? rttMs})
readWebNetworkMetrics() {
  if (!_navigator.has('connection')) {
    return (effectiveType: null, downlinkMbps: null, rttMs: null);
  }
  final conn = _navigator.getProperty<JSObject?>('connection'.toJS);
  if (conn == null) {
    return (effectiveType: null, downlinkMbps: null, rttMs: null);
  }
  final effectiveType = conn
      .getProperty<JSString?>('effectiveType'.toJS)
      ?.toDart
      .trim();
  final downlink = conn.getProperty<JSNumber?>('downlink'.toJS)?.toDartDouble;
  final rtt = conn.getProperty<JSNumber?>('rtt'.toJS)?.toDartInt;
  return (
    effectiveType:
        (effectiveType == null || effectiveType.isEmpty) ? null : effectiveType,
    downlinkMbps: downlink,
    rttMs: rtt,
  );
}
