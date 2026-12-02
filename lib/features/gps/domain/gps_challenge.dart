import 'package:hardware/core/sensor/challenge_engine.dart';

import 'distance_rules.dart';

/// Tiempo máximo del paso "caminar 20 metros", en segundos.
const int kWalkStepTimeoutSeconds = 120;

/// Pasos del reto de GPS: caminar 20 m (Req. 3.5).
const List<StepSpec<FixObservation>> kGpsChallengeSteps = [
  StepSpec<FixObservation>(
    id: 'walk_20m',
    instruction: 'Camina 20 metros.',
    timeoutSeconds: kWalkStepTimeoutSeconds,
    detector: WalkDetector(),
  ),
];

/// Crea un motor para el reto de GPS (caminar 20 m).
ChallengeEngine<FixObservation> buildGpsChallenge() =>
    ChallengeEngine<FixObservation>(
      kGpsChallengeSteps,
      isValid: (o) => o.distanceStepMeters.isFinite && o.accuracyMeters.isFinite,
    );
