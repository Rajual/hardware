import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/pointer_rules.dart';
import 'refresh_rate_state.dart';

export 'refresh_rate_state.dart';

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
