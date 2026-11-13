import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/services/haptics_service.dart';

abstract final class HapticsStrings {
  static const String unavailable = 'Háptica no disponible';
  static const String vibrate = 'Vibrar';
  static const String mediumImpact = 'Impacto medio';
  static const String selectionClick = 'Clic de selección';
  static String customVibration(int ms) => 'Vibración de $ms ms';
  static String customPattern(List<int> p) => 'Patrón: ${p.join(', ')} ms';
  static String failure(String action) => '$action: sin respuesta';
  static String name(HapticFeedbackKind k) => switch (k) {
    HapticFeedbackKind.vibrate => vibrate,
    HapticFeedbackKind.mediumImpact => mediumImpact,
    HapticFeedbackKind.selectionClick => selectionClick,
  };
}

/// Máximo de entradas conservadas en el registro visual.
const int kHapticLogLimit = 50;

class HapticsState extends Equatable {
  const HapticsState({
    this.log = const [],
    this.vibrationSupported,
    this.durationMs = 200,
    this.pattern = const [200, 100, 200],
  });

  /// Registro visual, el más reciente primero (Req. 9.8, 9.10, 9.11).
  final List<String> log;

  /// `null` mientras no se ha comprobado el motor de vibración.
  final bool? vibrationSupported;
  final int durationMs;
  final List<int> pattern;

  bool get unavailable => vibrationSupported == false;

  HapticsState copyWith({
    List<String>? log,
    bool? vibrationSupported,
    int? durationMs,
    List<int>? pattern,
  }) => HapticsState(
    log: log ?? this.log,
    vibrationSupported: vibrationSupported ?? this.vibrationSupported,
    durationMs: durationMs ?? this.durationMs,
    pattern: pattern ?? this.pattern,
  );

  @override
  List<Object?> get props => [log, vibrationSupported, durationMs, pattern];
}

/// Cubit de la demo de háptica (Req. 9.7-9.11).
class HapticsCubit extends Cubit<HapticsState> {
  HapticsCubit({required HapticsService service})
    : _service = service,
      super(const HapticsState());

  final HapticsService _service;

  /// Comprueba el motor de vibración y registra si no existe (Req. 9.10).
  Future<void> init() async {
    final result = await _service.hasVibrator();
    if (isClosed) return;
    final supported = result.getOrElse((_) => false);
    emit(state.copyWith(vibrationSupported: supported));
    if (!supported) _addLog(HapticsStrings.unavailable);
  }

  Future<void> trigger(HapticFeedbackKind kind) async {
    final result = await _service.feedback(kind);
    if (isClosed) return;
    final name = HapticsStrings.name(kind);
    _addLog(result.isRight() ? name : HapticsStrings.failure(name));
  }

  void setDuration(int ms) =>
      emit(state.copyWith(durationMs: clampHapticDuration(ms)));

  /// Añade un segmento (máximo 10) (Req. 9.9).
  void addSegment(int ms) {
    if (state.pattern.length >= kHapticMaxPatternSegments) return;
    emit(state.copyWith(pattern: [...state.pattern, clampHapticDuration(ms)]));
  }

  void removeLastSegment() {
    if (state.pattern.isEmpty) return;
    emit(
      state.copyWith(
        pattern: state.pattern.sublist(0, state.pattern.length - 1),
      ),
    );
  }

  Future<void> vibrateCustom() async {
    final ms = state.durationMs;
    final result = await _service.vibrateFor(ms);
    if (isClosed) return;
    _addLog(
      result.isRight()
          ? HapticsStrings.customVibration(ms)
          : HapticsStrings.unavailable,
    );
  }

  Future<void> vibratePattern() async {
    final pattern = state.pattern;
    final result = await _service.vibratePattern(pattern);
    if (isClosed) return;
    _addLog(
      result.isRight()
          ? HapticsStrings.customPattern(pattern)
          : HapticsStrings.unavailable,
    );
  }

  Future<void> cancel() async {
    await _service.cancel();
  }

  void _addLog(String entry) {
    final next = [entry, ...state.log];
    emit(
      state.copyWith(
        log: next.length > kHapticLogLimit
            ? next.sublist(0, kHapticLogLimit)
            : next,
      ),
    );
  }

  @override
  Future<void> close() {
    // Detiene cualquier vibración en curso al cerrar la demo.
    _service.cancel();
    return super.close();
  }
}
