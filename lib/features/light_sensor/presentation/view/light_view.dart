import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../../domain/light_rules.dart';
import '../bloc/light_bloc.dart';

abstract final class LightStrings {
  static const String title = 'Sensor de luz';
  static const String unit = 'lx';
  static String semantics(String value) => 'Iluminancia $value lux';
}

/// Vista simple del sensor de luz en lux.
class LightView extends StatelessWidget {
  const LightView({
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
    return BlocBuilder<LightBloc, SensorStreamState<double>>(
      builder: (context, state) {
        final bloc = context.read<LightBloc>();
        final lux = state.lastSample;
        final value = lux == null ? null : formatLux(lux);

        final cat = lux == null ? null : classifyLux(lux);
        final catName = switch (cat) {
          LightCategory.dark => 'Oscuro',
          LightCategory.indoor => 'Interior',
          LightCategory.bright => 'Brillante',
          null => 'Desconocido',
        };

        return DsSensorLabTemplate(
          title: LightStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: LightStrings.title,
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
              eyebrow: 'ILUMINANCIA AMBIENTAL',
              title: 'Sensor de luz',
              child: Semantics(
                label: value == null
                    ? SensorDemoStrings.noData
                    : LightStrings.semantics(value),
                excludeSemantics: true,
                child: Column(
                  children: [
                    Center(
                      child: Text(
                        '${value ?? SensorDemoStrings.noData} ${LightStrings.unit}',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              fontSize: kMinFontSize + 24,
                              fontWeight: FontWeight.w700,
                              fontFeatures: DsTypography.tabularFigures,
                            ),
                      ),
                    ),
                    const SizedBox(height: DsSpacing.sm),
                    DsMetricTile(label: 'Ambiente', value: catName),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
