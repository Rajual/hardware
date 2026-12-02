import 'package:hardware/core/sensor/challenge_engine.dart';
import 'tilt_rules.dart';

const int kAccelStepTimeoutSeconds = 30;

const List<StepSpec<AccelObservation>> kAccelChallengeSteps = [
  StepSpec<AccelObservation>(
    id: 'accel_flat',
    instruction: 'Coloca el teléfono plano sobre una mesa.',
    timeoutSeconds: kAccelStepTimeoutSeconds,
    detector: FlatDetector(),
  ),
  StepSpec<AccelObservation>(
    id: 'accel_tilt',
    instruction: 'Inclina el teléfono hacia un lado.',
    timeoutSeconds: kAccelStepTimeoutSeconds,
    detector: TiltDetector(),
  ),
];

ChallengeEngine<AccelObservation> buildAccelChallenge() =>
    ChallengeEngine<AccelObservation>(
      kAccelChallengeSteps,
      isValid: (o) => o.isValid,
    );
