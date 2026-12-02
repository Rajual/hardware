import 'package:hardware/core/sensor/challenge_engine.dart';

/// Categorías de iluminancia ambiental.
enum LightCategory { dark, indoor, bright }

/// Iluminancia en lux, redondeada a entero (Req. 7.6).
String formatLux(double value) {
  if (!value.isFinite || value < 0) return '0';
  return value.round().toString();
}

/// Umbrales fotométricos del sensor de luz ambiental (lux).
const double kDarkLuxThreshold = 10;
const double kBrightLuxThreshold = 1000;
const double kCoverDropRatio = 0.8;
const double kUnusualLux = 100000;
const int kDarkSuggestHoldSeconds = 3;
const int kSuggestCooldownSeconds = 60;
const int kLightStepTimeoutSeconds = 30;

/// Clasifica una iluminancia en lux.
///
/// Devuelve `null` (lectura inválida) cuando [lux] es negativa o no finita.
/// Menos de [kDarkLuxThreshold] es oscuro; desde ese valor y por debajo de
/// [kBrightLuxThreshold] es interior; desde [kBrightLuxThreshold] es intensa.
LightCategory? classifyLux(double lux) {
  if (!lux.isFinite || lux < 0) return null;
  if (lux < kDarkLuxThreshold) return LightCategory.dark;
  if (lux < kBrightLuxThreshold) return LightCategory.indoor;
  return LightCategory.bright;
}

/// Detector del paso "tapar el sensor".
///
/// La primera lectura válida fija la lectura base. El paso se completa cuando
/// aparece una lectura de categoría oscuro que cae al menos
/// [kCoverDropRatio] (80 %) respecto de la base. Las lecturas inválidas se
/// ignoran. Inmutable: cada [advance] devuelve un detector nuevo.
class CoverDetector implements StepDetector<double> {
  const CoverDetector() : this._(null, false);

  const CoverDetector._(this._base, this._completed);

  final double? _base;
  final bool _completed;

  @override
  StepAdvance<double> advance(double observation, DateTime at) {
    if (_completed) {
      return StepAdvance(next: this, progress: 1, done: true);
    }
    if (classifyLux(observation) == null) {
      return StepAdvance(next: this, progress: _progressOf(null), done: false);
    }
    final base = _base;
    if (base == null) {
      // Primera lectura válida: solo fija la base.
      return StepAdvance(
        next: CoverDetector._(observation, false),
        progress: 0,
        done: false,
      );
    }
    final isDark = classifyLux(observation) == LightCategory.dark;
    final dropped = observation <= base * (1 - kCoverDropRatio);
    if (isDark && dropped) {
      return StepAdvance(
        next: CoverDetector._(base, true),
        progress: 1,
        done: true,
      );
    }
    return StepAdvance(
      next: this,
      progress: _progressOf(observation),
      done: false,
    );
  }

  double _progressOf(double? lux) {
    final base = _base;
    if (lux == null || base == null || base <= 0) return 0;
    final drop = (1 - lux / base) / kCoverDropRatio;
    // Nunca 1 mientras no se haya completado el paso.
    return drop.clamp(0.0, 0.99);
  }

  @override
  StepDetector<double> reset() => const CoverDetector();
}

/// Detector del paso "destapar el sensor".
///
/// Se completa con la primera lectura válida cuya categoría no es oscuro.
/// Se inicia cuando el paso de tapar ya se completó. Las lecturas inválidas
/// se ignoran.
class UncoverDetector implements StepDetector<double> {
  const UncoverDetector() : this._(false);

  const UncoverDetector._(this._completed);

  final bool _completed;

  @override
  StepAdvance<double> advance(double observation, DateTime at) {
    if (_completed) {
      return StepAdvance(next: this, progress: 1, done: true);
    }
    final category = classifyLux(observation);
    if (category != null && category != LightCategory.dark) {
      return const StepAdvance(
        next: UncoverDetector._(true),
        progress: 1,
        done: true,
      );
    }
    return StepAdvance(next: this, progress: 0, done: false);
  }

  @override
  StepDetector<double> reset() => const UncoverDetector();
}

/// Pasos del reto de luz: tapar -> destapar (Req. 4.4, 4.5).
const List<StepSpec<double>> kLightChallengeSteps = [
  StepSpec<double>(
    id: 'light_cover',
    instruction: 'Tapa el sensor de luz con la mano.',
    timeoutSeconds: kLightStepTimeoutSeconds,
    detector: CoverDetector(),
  ),
  StepSpec<double>(
    id: 'light_uncover',
    instruction: 'Quita la mano del sensor de luz.',
    timeoutSeconds: kLightStepTimeoutSeconds,
    detector: UncoverDetector(),
  ),
];

/// Crea un motor para el reto de luz (tapar, destapar).
ChallengeEngine<double> buildLightChallenge() => ChallengeEngine<double>(
  kLightChallengeSteps,
  isValid: (lux) => lux.isFinite,
);
