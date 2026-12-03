/// Stub para plataformas IO donde `navigator.connection` no existe.
({String? effectiveType, double? downlinkMbps, int? rttMs})
readWebNetworkMetrics() =>
    (effectiveType: null, downlinkMbps: null, rttMs: null);
