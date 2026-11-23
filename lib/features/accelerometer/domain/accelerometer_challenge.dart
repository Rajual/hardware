import 'package:hardware/core/learning/challenge.dart';
import 'package:hardware/core/learning/challenge_engine.dart';
import 'tilt_rules.dart';

const int kAccelStepTimeoutSeconds = 30;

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

ChallengeEngine<AccelObservation> buildAccelChallenge() =>
    ChallengeEngine<AccelObservation>(
      kAccelChallengeSteps,
      isValid: (o) => o.isValid,
    );
