import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/learning/challenge.dart';
import 'package:hardware/core/learning/challenge_cubit.dart';
import 'package:hardware/core/learning/code_insights.dart';
import 'package:hardware/core/learning/failure_rules.dart';
import 'package:hardware/core/learning/interpretation_rules.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/core/sensor_stream/sensor_display.dart';
import 'package:hardware/features/accelerometer/presentation/widgets/bubble_level.dart';

import '../../domain/accel_sample.dart';
import '../../domain/accelerometer_challenge.dart';
import '../../domain/tilt_rules.dart';
import '../bloc/accelerometer_bloc.dart';

/// Textos en español de la demo de acelerómetro.
abstract final class AccelerometerStrings {
  static const String title = 'Acelerómetro';
  static const String rateLabel = 'Frecuencia de muestreo';
  static const String retry = 'Reintentar';
  static const String retryHint = 'Reintentar la suscripción al acelerómetro';
  static const String noData = '--';
  static String rate(SamplingRate r) => switch (r) {
    SamplingRate.game => 'Juego (20 ms)',
    SamplingRate.ui => 'Interfaz (66 ms)',
    SamplingRate.normal => 'Normal (200 ms)',
  };
}

/// Vista de la demo de acelerómetro (Req. 4.2, 4.3, 4.4, 4.6, 4.7, 18.3,
/// Stitch Feature 01: Nivel de Burbuja + Medidor de Pico G).
class AccelerometerView extends StatefulWidget {
  const AccelerometerView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final LifecycleCoordinator? coordinator;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<AccelerometerView> createState() => _AccelerometerViewState();
}

class _AccelerometerViewState extends State<AccelerometerView> {
  late final ChallengeCubit<AccelObservation> _challengeCubit;
  bool _challengeStarted = false;
  double _peakG = 0;

  @override
  void initState() {
    super.initState();
    _challengeCubit = ChallengeCubit<AccelObservation>(buildAccelChallenge());
  }

  @override
  void dispose() {
    _challengeCubit.close();
    super.dispose();
  }

  void _onSample(AccelSample sample) {
    final mag = math.sqrt(
      sample.x * sample.x + sample.y * sample.y + sample.z * sample.z,
    );
    final gForce = mag / 9.80665;
    if (gForce.isFinite && gForce > _peakG) {
      setState(() => _peakG = gForce);
    }
    if (_challengeStarted) {
      _challengeCubit.observe(
        AccelObservation(sample.x, sample.y, sample.z),
        sample.at,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AccelerometerBloc, AccelerometerState>(
      listenWhen: (a, b) => a.lastSample != b.lastSample,
      listener: (context, state) {
        if (state.lastSample != null) _onSample(state.lastSample!);
      },
      builder: (context, state) {
        final bloc = context.read<AccelerometerBloc>();
        final s = state.lastSample;
        final mag = s == null
            ? null
            : math.sqrt(s.x * s.x + s.y * s.y + s.z * s.z);

        return InteractiveDemoTemplate(
          title: AccelerometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: widget.coordinator,
            name: AccelerometerStrings.title,
            bloc: bloc,
            isActive: (s) => s.subscriptionActive,
            pause: () => bloc.add(const AccelPaused()),
            resume: () => bloc.add(const AccelResumed()),
            errorOf: (s) => s.error,
          ),
          visualization: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FailureExplainer(
                    explanation: explainFailure(state.error!),
                    technicalDetail: state.error!.message,
                    onRetry: () => bloc.add(const AccelRetryRequested()),
                  ),
                ),
              DsSectionCard(
                eyebrow: 'TELEMETRÍA MEMS • 3 EJES',
                title: 'Vector gravitacional y nivel',
                footer: _peakG > 0
                    ? DsActionButton(
                        label: 'Reiniciar pico G',
                        icon: Icons.refresh,
                        variant: DsButtonVariant.secondary,
                        onPressed: () => setState(() => _peakG = 0),
                      )
                    : null,
                child: Column(
                  children: [
                    DsAxisTriplet(
                      x: s == null ? null : formatAxis(s.x),
                      y: s == null ? null : formatAxis(s.y),
                      z: s == null ? null : formatAxis(s.z),
                      noDataPlaceholder: AccelerometerStrings.noData,
                    ),
                    const SizedBox(height: DsSpacing.md),
                    Center(
                      child: BubbleLevel(
                        x: s?.x,
                        y: s?.y,
                        z: s?.z,
                      ),
                    ),
                    const SizedBox(height: DsSpacing.md),
                    Wrap(
                      spacing: DsSpacing.sm,
                      runSpacing: DsSpacing.sm,
                      children: [
                        DsMetricTile(
                          icon: Icons.speed,
                          label: 'Magnitud |a|',
                          value: mag != null && mag.isFinite
                              ? '${mag.toStringAsFixed(2)} m/s²'
                              : AccelerometerStrings.noData,
                        ),
                        DsMetricTile(
                          icon: Icons.bolt,
                          label: 'Pico Máx G',
                          value: _peakG > 0
                              ? '${_peakG.toStringAsFixed(2)} g'
                              : AccelerometerStrings.noData,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          explanation: ExplanationPanel(
            component: ComponentId.accelerometer,
            interpretation: s == null ? null : interpretAccel(s.x, s.y, s.z),
          ),
          challenge:
              BlocBuilder<
                ChallengeCubit<AccelObservation>,
                ChallengeProgress
              >(
                bloc: _challengeCubit,
                builder: (context, progress) => ChallengeCard(
                  steps: const [StepKey.accelFlat, StepKey.accelTilt],
                  progress: progress,
                  started: _challengeStarted,
                  onStart: () {
                    setState(() => _challengeStarted = true);
                    if (s != null) {
                      _challengeCubit.observe(
                        AccelObservation(s.x, s.y, s.z),
                        s.at,
                      );
                    }
                  },
                  onSkip: () => _challengeCubit.skip(),
                  onRetry: () => _challengeCubit.retryStep(),
                  onReset: () {
                    setState(() => _challengeStarted = false);
                    _challengeCubit.reset();
                  },
                ),
              ),
          frequencySelector: SensorRateSelector(
            selected: state.rate,
            onSelected: (r) => bloc.add(AccelRateChanged(r)),
          ),
          codeInsight: codeInsightFor(ComponentId.accelerometer) == null
              ? null
              : CodeInsightCard(
                  insight: codeInsightFor(ComponentId.accelerometer)!,
                  onOpenTheory: widget.onOpenTheory,
                ),
        );
      },
    );
  }
}
