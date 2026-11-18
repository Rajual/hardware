import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/rate/ui_rate_limiter.dart';
import 'package:hardware/domain/entities/learning/sample_window.dart';
import 'package:hardware/domain/rules/learning/learning_constants.dart';

/// Estado de las series de una gráfica en vivo.
class SeriesState extends Equatable {
  const SeriesState({required this.window, required this.seriesCount});

  /// Estado inicial con ventana vacía.
  const SeriesState.initial({required int seriesCount})
    : this(
        window: const SampleWindow<List<double>>.empty(),
        seriesCount: seriesCount,
      );

  final SampleWindow<List<double>> window;
  final int seriesCount;

  @override
  List<Object?> get props => [window.version, seriesCount];
}

/// Mantiene la ventana de 10 s de una gráfica (Req. 8.2, 8.6, 8.7, 8.8).
///
/// Ingiere todas las muestras en la ventana, pero solo emite un estado nuevo
/// cuando el [UiRateLimiter] lo acepta (15 por segundo por defecto), de modo
/// que los painters repinten como máximo a esa frecuencia.
class SeriesCubit extends Cubit<SeriesState> {
  SeriesCubit({required int seriesCount, UiRateLimiter<int>? repaintLimiter})
    : _seriesCount = seriesCount,
      _limiter =
          repaintLimiter ??
          UiRateLimiter<int>(maxPerSecond: kChartRepaintPerSecond),
      super(SeriesState.initial(seriesCount: seriesCount));

  final int _seriesCount;
  final UiRateLimiter<int> _limiter;

  /// Ventana completa, siempre al día aunque no se haya emitido.
  SampleWindow<List<double>> _window = const SampleWindow<List<double>>.empty();

  /// Añade una muestra. Siempre se ingiere; la emisión depende del limitador.
  ///
  /// Se ignoran las muestras con un número de valores distinto de
  /// `seriesCount` o con valores no finitos.
  void add(List<double> values, DateTime at) {
    if (isClosed) return;
    if (values.length != _seriesCount || !values.every((v) => v.isFinite)) {
      return;
    }
    final next = _window.append(List<double>.unmodifiable(values), at);
    if (identical(next, _window)) return; // fuera de orden: sin cambios
    _window = next;
    final accepted = _limiter.accept([Timestamped<int>(next.version, at)]);
    if (accepted.isNotEmpty) {
      emit(SeriesState(window: _window, seriesCount: _seriesCount));
    }
  }

  /// Vacía la ventana y reinicia el limitador (Req. 8.8).
  void clear() {
    if (isClosed) return;
    _window = const SampleWindow<List<double>>.empty();
    _limiter.reset();
    emit(SeriesState.initial(seriesCount: _seriesCount));
  }

  @override
  Future<void> close() {
    _window = const SampleWindow<List<double>>.empty();
    _limiter.reset();
    return super.close();
  }
}
