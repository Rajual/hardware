import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../bloc/barometer_bloc.dart';

abstract final class BarometerStrings {
  static const String title = 'Barómetro';
  static const String unit = 'hPa';
  static String semantics(String value) => 'Presión atmosférica $value hPa';
}

/// Vista simple de la demo de barómetro en hPa.
class BarometerView extends StatelessWidget {
  const BarometerView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final LifecycleCoordinator? coordinator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarometerBloc, SensorStreamState<BarometerSample>>(
      builder: (context, state) {
        final bloc = context.read<BarometerBloc>();
        final s = state.lastSample;
        final value = s == null ? null : formatHectopascals(s.hectopascals);

        return DsSensorLabTemplate(
          title: BarometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: BarometerStrings.title,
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
              eyebrow: 'PRESIÓN ATMOSFÉRICA',
              title: 'Barómetro',
              child: Semantics(
                label: value == null
                    ? SensorDemoStrings.noData
                    : BarometerStrings.semantics(value),
                excludeSemantics: true,
                child: Center(
                  child: Text(
                    '${value ?? SensorDemoStrings.noData} ${BarometerStrings.unit}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: kMinFontSize + 24,
                      fontWeight: FontWeight.w700,
                      fontFeatures: DsTypography.tabularFigures,
                    ),
                  ),
                ),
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
