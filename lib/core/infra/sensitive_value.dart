/// Valor sensible (coordenadas, SSID, IP, id, contenido NFC) a enmascarar.
class SensitiveValue {
  const SensitiveValue(this.raw);

  final String raw;

  /// Evita filtrar el valor por `toString`.
  @override
  String toString() => 'SensitiveValue(***)';
}
