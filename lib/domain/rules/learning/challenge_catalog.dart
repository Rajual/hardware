import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/rules/learning/challenge_engine.dart';
import 'package:hardware/domain/rules/learning/distance_rules.dart';
import 'package:hardware/domain/rules/learning/light_rules.dart';
import 'package:hardware/domain/rules/learning/tilt_rules.dart';

/// Tiempo máximo de cada paso del reto de acelerómetro, en segundos.
const int kAccelStepTimeoutSeconds = 30;

/// Tiempo máximo del paso "caminar 20 metros", en segundos.
const int kWalkStepTimeoutSeconds = 120;

/// Tiempo máximo de cada paso del reto de luz, en segundos.
const int kLightStepTimeoutSeconds = 30;

/// Pasos del reto de acelerómetro: plano → inclinar (Req. 2.1, 2.2).
const List<StepSpec<AccelObservation>> kAccelChallengeSteps = [
  StepSpec<AccelObservation>(
    id: StepKey.accelFlat,
    timeoutSeconds: kAccelStepTimeoutSeconds,
    detector: FlatDetector(),
  ),
  StepSpec<AccelObservation>(
    id: StepKey.accelTilt,
    timeoutSeconds: kAccelStepTimeoutSeconds,
    detector: TiltDetector(),
  ),
];

/// Pasos del reto de GPS: caminar 20 m (Req. 3.5).
const List<StepSpec<FixObservation>> kGpsChallengeSteps = [
  StepSpec<FixObservation>(
    id: StepKey.walk20m,
    timeoutSeconds: kWalkStepTimeoutSeconds,
    detector: WalkDetector(),
  ),
];

/// Pasos del reto de luz: tapar → destapar (Req. 4.4, 4.5).
const List<StepSpec<double>> kLightChallengeSteps = [
  StepSpec<double>(
    id: StepKey.lightCover,
    timeoutSeconds: kLightStepTimeoutSeconds,
    detector: CoverDetector(),
  ),
  StepSpec<double>(
    id: StepKey.lightUncover,
    timeoutSeconds: kLightStepTimeoutSeconds,
    detector: UncoverDetector(),
  ),
];

/// Crea un motor para el reto de acelerómetro (plano, inclinar).
ChallengeEngine<AccelObservation> buildAccelChallenge() =>
    ChallengeEngine<AccelObservation>(
      kAccelChallengeSteps,
      isValid: (o) => o.isValid,
    );

/// Crea un motor para el reto de GPS (caminar 20 m).
ChallengeEngine<FixObservation> buildGpsChallenge() =>
    ChallengeEngine<FixObservation>(
      kGpsChallengeSteps,
      isValid: (o) => o.distanceStepMeters.isFinite && o.accuracyMeters.isFinite,
    );

/// Crea un motor para el reto de luz (tapar, destapar).
ChallengeEngine<double> buildLightChallenge() => ChallengeEngine<double>(
  kLightChallengeSteps,
  isValid: (lux) => lux.isFinite,
);
