import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../bloc/magnetometer_bloc.dart';

abstract final class MagnetometerStrings {
  static const String title = 'Magnetómetro';
  static const String unit = 'µT';
}

/// Vista minimalista de la demo de magnetómetro.
class MagnetometerView extends StatelessWidget {
  const MagnetometerView({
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
    return BlocBuilder<MagnetometerBloc, SensorStreamState<MagnetometerSample>>(
      builder: (context, state) {
        final bloc = context.read<MagnetometerBloc>();
        final s = state.lastSample;
        final magnitude = s == null
            ? null
            : math.sqrt(s.x * s.x + s.y * s.y + s.z * s.z);

        return DsSensorLabTemplate(
          title: MagnetometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: MagnetometerStrings.title,
            bloc: bloc,
            isActive: (s) => s.subscriptionActive,
            pause: () => bloc.add(const SensorPaused()),
            resume: () => bloc.add(const SensorResumed()),
            errorOf: (s) => s.error,
          ),
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          sections: [
            if (state.error != null)
              SensorErrorBanner(
                message: state.error!.message,
                onRetry: () => bloc.add(const SensorRetryRequested()),
              ),
            DsSectionCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                children: [
                  Text(
                    'CAMPO MAGNÉTICO TOTAL',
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
                        : '${magnitude.toStringAsFixed(1)} ${MagnetometerStrings.unit}',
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
                    x: s?.x.toStringAsFixed(1),
                    y: s?.y.toStringAsFixed(1),
                    z: s?.z.toStringAsFixed(1),
                    unit: MagnetometerStrings.unit,
                  ),
                ],
              ),
            ),
            SensorRateSelector(
              selected: state.rate,
              onSelected: (r) => bloc.add(SensorRateChanged(r)),
            ),
          ],
        );
      },
    );
  }
}
