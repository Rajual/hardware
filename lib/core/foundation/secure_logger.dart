import 'dart:developer' as developer;

/// Registro seguro que enmascara datos sensibles (Requisitos 8.17, 14.1).
class SecureLogger {
  const SecureLogger._();

  static const String _token = '***';

  static final RegExp _mac = RegExp(
    r'\b[0-9A-Fa-f]{2}(?:[:-][0-9A-Fa-f]{2}){5}\b',
  );

  static final RegExp _ipv6 = RegExp(
    r'(?<![0-9A-Fa-f:])(?:[0-9A-Fa-f]{0,4}:){2,7}[0-9A-Fa-f]{0,4}(?![0-9A-Fa-f:])',
  );

  static final RegExp _ipv4 = RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b');

  static final RegExp _coordinate = RegExp(
    r'(?<![\w.])-?\d{1,3}\.\d{3,}(?![\w.])',
  );

  static final RegExp _ssid = RegExp(
    r'(ssid\s*[=:]\s*)(?:"[^"]*"|\x27[^\x27]*\x27|[^\s,;]+)',
    caseSensitive: false,
  );

  /// Reemplaza cada ocurrencia (sin distinguir mayúsculas) de [values] por
  /// `***` y aplica patrones de IPv4/IPv6, coordenadas, SSID y MAC.
  static String mask(String message, Iterable<SensitiveValue> values) {
    final raws =
        values.map((v) => v.raw).where((r) => r.isNotEmpty).toSet().toList()
          ..sort((a, b) => b.length.compareTo(a.length));

    var result = message;
    for (final raw in raws) {
      result = result.replaceAll(
        RegExp(RegExp.escape(raw), caseSensitive: false, unicode: true),
        _token,
      );
    }

    result = result
        .replaceAllMapped(_ssid, (m) => '${m.group(1)}$_token')
        .replaceAll(_mac, _token)
        .replaceAll(_ipv6, _token)
        .replaceAll(_ipv4, _token)
        .replaceAll(_coordinate, _token);
    return result;
  }

  /// Registra [message] ya enmascarado.
  static void log(
    String message, {
    Iterable<SensitiveValue> values = const [],
    String name = 'app',
  }) {
    developer.log(mask(message, values), name: name);
  }
}

/// Valor sensible (coordenadas, SSID, IP, id, contenido NFC) a enmascarar.
class SensitiveValue {
  const SensitiveValue(this.raw);

  final String raw;

  /// Evita filtrar el valor por `toString`.
  @override
  String toString() => 'SensitiveValue(***)';
}
