import 'dart:collection';

/// Valor con la marca de tiempo en la que fue producido.
class Timestamped<T> {
  const Timestamped(this.value, this.timestamp);

  final T value;
  final DateTime timestamp;
}

/// Limita la frecuencia de emisión hacia la interfaz (Requisitos 13.6, 16.5).
///
/// Es determinista: solo usa las marcas de tiempo de las muestras, nunca el
/// reloj real. Conserva el orden de llegada y descarta las muestras que
/// superarían `maxPerSecond` emisiones en cualquier ventana de 1 segundo.
class UiRateLimiter<T> {
  UiRateLimiter({this.maxPerSecond = 30})
    : assert(maxPerSecond > 0, 'maxPerSecond debe ser positivo');

  final int maxPerSecond;

  static const int _microsPerSecond = 1000000;

  /// Marcas (en microsegundos) de las últimas `maxPerSecond` emisiones.
  final Queue<int> _recent = Queue<int>();

  /// Devuelve las muestras a emitir, en el mismo orden de entrada.
  List<Timestamped<T>> accept(List<Timestamped<T>> samples) {
    final emitted = <Timestamped<T>>[];
    for (final sample in samples) {
      final t = sample.timestamp.microsecondsSinceEpoch;
      if (_canEmit(t)) {
        _recent.addLast(t);
        if (_recent.length > maxPerSecond) {
          _recent.removeFirst();
        }
        emitted.add(sample);
      }
    }
    return emitted;
  }

  /// Reinicia el estado interno.
  void reset() => _recent.clear();

  bool _canEmit(int t) {
    if (_recent.isEmpty) return true;
    // Intervalo mínimo de 1000 / maxPerSecond ms (aritmética entera).
    if ((t - _recent.last) * maxPerSecond < _microsPerSecond) return false;
    // Ventana cerrada de 1 s: la emisión número `maxPerSecond` anterior debe
    // haber ocurrido estrictamente antes de hace 1 s.
    if (_recent.length >= maxPerSecond &&
        t - _recent.first <= _microsPerSecond) {
      return false;
    }
    return true;
  }
}
