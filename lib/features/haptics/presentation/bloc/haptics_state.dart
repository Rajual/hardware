import 'package:equatable/equatable.dart';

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
