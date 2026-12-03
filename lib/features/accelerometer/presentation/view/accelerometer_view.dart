import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../bloc/accelerometer_bloc.dart';

/// Textos en español de la demo de acelerómetro.
abstract final class AccelerometerStrings {
  static const String title = 'Acelerómetro';
  static const String unit = 'm/s²';
  static const String retry = 'Reintentar';
}

/// Vista minimalista de la demo de acelerómetro.
class AccelerometerView extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return BlocBuilder<AccelerometerBloc, AccelerometerState>(
      builder: (context, state) {
        final bloc = context.read<AccelerometerBloc>();
        final s = state.lastSample;
        final magnitude = s == null
            ? null
            : math.sqrt(s.x * s.x + s.y * s.y + s.z * s.z);

        return DsSensorLabTemplate(
          title: AccelerometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: AccelerometerStrings.title,
            bloc: bloc,
            isActive: (s) => s.subscriptionActive,
            pause: () => bloc.add(const AccelPaused()),
            resume: () => bloc.add(const AccelResumed()),
            errorOf: (s) => s.error,
          ),
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          sections: [
            if (state.error != null)
              SensorErrorBanner(
                message: state.error!.message,
                onRetry: () => bloc.add(const AccelRetryRequested()),
              ),
            DsSectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                children: [
                  Text(
                    'MAGNITUD TOTAL',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.1,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: DsSpacing.xs),
                  Text(
                    magnitude == null
                        ? SensorDemoStrings.noData
                        : '${magnitude.toStringAsFixed(2)} ${AccelerometerStrings.unit}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      fontFeatures: DsTypography.tabularFigures,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: DsSpacing.md),
                    child: Divider(height: 1),
                  ),
                  SensorAxisRow(
                    x: s?.x.toStringAsFixed(2),
                    y: s?.y.toStringAsFixed(2),
                    z: s?.z.toStringAsFixed(2),
                    unit: AccelerometerStrings.unit,
                  ),
                ],
              ),
            ),
            SensorRateSelector(
              selected: state.rate,
              onSelected: (r) => bloc.add(AccelRateChanged(r)),
            ),
          ],
        );
      },
    );
  }
}
