import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/rules/pointer_rules.dart';

/// Estado de la demo de refresco de pantalla (Req. 7.11).
class RefreshRateState extends Equatable {
  const RefreshRateState({this.hz = 0});

  /// Tasa de refresco en Hz; 0 mientras no hay datos.
  final double hz;

  @override
  List<Object?> get props => [hz];
}

/// Calcula la tasa de refresco a partir de los intervalos entre fotogramas.
///
/// [frameIntervals] emite el tiempo transcurrido entre fotogramas consecutivos
/// (derivado de `FrameTiming`). El estado se actualiza cada [updateInterval]
/// (1 s por defecto) usando [refreshRateHz] sobre las últimas [windowSize]
/// muestras.
class RefreshRateCubit extends Cubit<RefreshRateState> {
  RefreshRateCubit({
    required Stream<Duration> frameIntervals,
    this.updateInterval = const Duration(seconds: 1),
    this.windowSize = 120,
  }) : super(const RefreshRateState()) {
    _subscription = frameIntervals.listen(_onInterval);
    _timer = Timer.periodic(updateInterval, (_) => _publish());
  }

  final Duration updateInterval;
  final int windowSize;

  final List<Duration> _window = [];
  StreamSubscription<Duration>? _subscription;
  Timer? _timer;

  void _onInterval(Duration d) {
    _window.add(d);
    if (_window.length > windowSize) _window.removeAt(0);
  }

  void _publish() {
    if (isClosed || _window.isEmpty) return;
    final hz = refreshRateHz(_window);
    emit(RefreshRateState(hz: double.parse(hz.toStringAsFixed(1))));
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _subscription?.cancel();
    return super.close();
  }
}
