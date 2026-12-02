import 'package:glados/glados.dart';
import 'package:hardware/core/sensor/challenge_engine.dart';

/// Instante base de los escenarios generados (UTC, sin reloj real).
final DateTime kGeneratedEpoch = DateTime.utc(2025, 1, 1);

/// Detector sintético e inmutable: se cumple tras [hitsNeeded] observaciones
/// consecutivas con valor >= [threshold]. El progreso devuelto NO está
/// acotado a propósito, para comprobar que el motor lo recorta a [0, 1].
class SyntheticDetector implements StepDetector<double> {
  const SyntheticDetector({
    required this.threshold,
    this.hitsNeeded = 1,
    this.hits = 0,
  });

  final double threshold;
  final int hitsNeeded;
  final int hits;

  @override
  StepAdvance<double> advance(double observation, DateTime at) {
    final hit = observation >= threshold;
    final newHits = hit ? hits + 1 : 0;
    return StepAdvance<double>(
      next: SyntheticDetector(
        threshold: threshold,
        hitsNeeded: hitsNeeded,
        hits: newHits,
      ),
      progress: observation / threshold + newHits / hitsNeeded,
      done: newHits >= hitsNeeded,
    );
  }

  @override
  StepDetector<double> reset() =>
      SyntheticDetector(threshold: threshold, hitsNeeded: hitsNeeded);
}

/// Definición sintética de un reto (N >= 1 pasos).
class SyntheticChallenge {
  const SyntheticChallenge(this.specs);

  final List<StepSpec<double>> specs;

  /// Crea un motor nuevo (el motor guarda estado interno de detectores).
  ChallengeEngine<double> buildEngine() => ChallengeEngine<double>(specs);
}

enum EventKind { observe, skip, retry }

/// Evento de un escenario: observación, omitir o reintentar.
class EngineEvent {
  const EngineEvent(this.kind, this.value, this.at);

  final EventKind kind;
  final double value;
  final DateTime at;
}

SyntheticChallenge decodeChallenge(List<int> raw) {
  final specs = <StepSpec<double>>[
    for (final n in raw)
      StepSpec<double>(
        id: const ['accel_flat', 'accel_tilt', 'walk_20m', 'light_cover', 'light_uncover'][n % 5],
        instruction: 'Paso ${n + 1}',
        timeoutSeconds: 1 + (n ~/ 10) % 5,
        detector: SyntheticDetector(
          threshold: 1.0 + n % 10,
          hitsNeeded: 1 + (n ~/ 50) % 3,
        ),
      ),
  ];
  return SyntheticChallenge(specs);
}

/// Decodifica enteros en eventos con marcas de tiempo no decrecientes.
/// Los saltos llegan a 4 s para cubrir huecos mayores que la pausa de 2 s.
List<EngineEvent> decodeEvents(List<int> raw) {
  var micros = 0;
  final events = <EngineEvent>[];
  for (final n in raw) {
    micros += (n % 4000) * 1000;
    final at = kGeneratedEpoch.add(Duration(microseconds: micros));
    final selector = (n ~/ 4000) % 10;
    final value = ((n * 7919) % 2000) / 100.0 - 5.0; // [-5, 15)
    final kind = switch (selector) {
      7 => EventKind.skip,
      8 => EventKind.retry,
      _ => EventKind.observe,
    };
    events.add(EngineEvent(kind, value, at));
  }
  return events;
}

/// Marcas no decrecientes a partir de saltos en milisegundos (0..4000).
List<DateTime> decodeTimestamps(List<int> deltasMs) {
  var micros = 0;
  return [
    for (final d in deltasMs)
      kGeneratedEpoch.add(Duration(microseconds: micros += (d % 4001) * 1000)),
  ];
}

/// Valor no finito (NaN, +inf, -inf) según el código.
double nonFiniteValue(int code) => switch (code % 3) {
  0 => double.nan,
  1 => double.infinity,
  _ => double.negativeInfinity,
};

extension LearningGenerators on Any {
  /// Marcas de tiempo no decrecientes (como saltos en ms, ver [decodeTimestamps]).
  Generator<List<int>> get timestampDeltas => list(intInRange(0, 4001));

  /// Saltos pequeños (0..39 ms) en listas de hasta 900 elementos, para
  /// cubrir tanto el límite de 600 muestras como el de 10 s.
  Generator<List<int>> get windowDeltas =>
      listWithLengthInRange(0, 900, intInRange(0, 40));

  /// Definiciones sintéticas con 1 a 5 pasos.
  Generator<SyntheticChallenge> get syntheticChallenge => nonEmptyList(
    intInRange(0, 1000),
  ).map((raw) => decodeChallenge(raw.take(5).toList()));

  /// Secuencias de eventos con marcas no decrecientes.
  Generator<List<EngineEvent>> get engineEvents =>
      list(intInRange(0, 40000)).map(decodeEvents);

  /// Códigos de ruido: 0 = no insertar; otro valor = insertar no finito.
  Generator<List<int>> get noiseCodes => list(intInRange(0, 4));
}
