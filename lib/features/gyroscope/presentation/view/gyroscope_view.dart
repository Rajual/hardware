import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../bloc/gyroscope_bloc.dart';

abstract final class GyroscopeStrings {
  static const String title = 'Giroscopio';
  static const String unit = 'rad/s';
}

/// Vista simple de la demo de giroscopio en rad/s.
class GyroscopeView extends StatelessWidget {
  const GyroscopeView({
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
    return BlocBuilder<GyroscopeBloc, SensorStreamState<GyroscopeSample>>(
      builder: (context, state) {
        final bloc = context.read<GyroscopeBloc>();
        final s = state.lastSample;

        return DsSensorLabTemplate(
          title: GyroscopeStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: GyroscopeStrings.title,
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
              eyebrow: 'VELOCIDAD ANGULAR',
              title: 'Giroscopio (X, Y, Z)',
              child: Wrap(
                spacing: DsSpacing.sm,
                runSpacing: DsSpacing.sm,
                children: [
                  DsMetricTile(
                    label: 'Eje X',
                    value: s == null
                        ? SensorDemoStrings.noData
                        : '${s.x.toStringAsFixed(2)} ${GyroscopeStrings.unit}',
                  ),
                  DsMetricTile(
                    label: 'Eje Y',
                    value: s == null
                        ? SensorDemoStrings.noData
                        : '${s.y.toStringAsFixed(2)} ${GyroscopeStrings.unit}',
                  ),
                  DsMetricTile(
                    label: 'Eje Z',
                    value: s == null
                        ? SensorDemoStrings.noData
                        : '${s.z.toStringAsFixed(2)} ${GyroscopeStrings.unit}',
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
