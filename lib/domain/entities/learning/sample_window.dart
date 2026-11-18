import 'package:equatable/equatable.dart';
import 'package:hardware/domain/rules/learning/learning_constants.dart';

/// Valor asociado a una marca de tiempo.
class TimedValue<T> extends Equatable {
  const TimedValue(this.value, this.at);

  final T value;
  final DateTime at;

  @override
  List<Object?> get props => [value, at];
}

/// Ventana inmutable de muestras recientes.
///
/// Retiene como máximo [maxSamples] muestras y solo las de los últimos
/// [span] respecto de la marca de la última muestra añadida. Las muestras con
/// marca anterior a la última retenida se descartan (Req. 8.5). [version]
/// aumenta únicamente cuando cambia el contenido, de modo que los painters
/// puedan comparar versiones en lugar de listas.
class SampleWindow<T> extends Equatable {
  /// Ventana vacía.
  const SampleWindow.empty() : this._(const [], 0);

  const SampleWindow._(this._items, this.version);

  static const Duration span = Duration(seconds: kWindowSpanSeconds);
  static const int maxSamples = kWindowMaxSamples;

  final List<TimedValue<T>> _items;

  /// Incrementa cada vez que cambia el contenido de la ventana.
  final int version;

  /// Muestras retenidas en orden de llegada (solo lectura).
  List<TimedValue<T>> get items => _items;

  bool get isEmpty => _items.isEmpty;
  int get length => _items.length;

  /// Devuelve una ventana con la muestra añadida.
  ///
  /// Si [at] es anterior a la última marca retenida, devuelve esta misma
  /// instancia sin cambios. Elimina las muestras anteriores a `at - span` y
  /// recorta por la cabeza hasta [maxSamples].
  SampleWindow<T> append(T value, DateTime at) {
    if (_items.isNotEmpty && at.isBefore(_items.last.at)) {
      return this;
    }
    final cutoff = at.subtract(span);
    var start = 0;
    while (start < _items.length && _items[start].at.isBefore(cutoff)) {
      start++;
    }
    // Copia tipada: la ventana vacía comparte una lista const de tipo Never.
    final kept = List<TimedValue<T>>.of(_items.skip(start))
      ..add(TimedValue<T>(value, at));
    final overflow = kept.length - maxSamples;
    final trimmed = overflow > 0 ? kept.sublist(overflow) : kept;
    return SampleWindow<T>._(
      List<TimedValue<T>>.unmodifiable(trimmed),
      version + 1,
    );
  }

  @override
  List<Object?> get props => [version, _items];
}
