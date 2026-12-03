import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

import '../bloc/proximity_bloc.dart';

abstract final class ProximityStrings {
  static const String title = 'Sensor de proximidad';
  static const String near = 'Cerca';
  static const String far = 'Lejos';

  static String semantics(bool near) =>
      near ? 'Objeto cercano' : 'Ningún objeto cercano';
}

/// Vista simple del sensor de proximidad.
class ProximityView extends StatelessWidget {
  const ProximityView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    this.clock,
    super.key,
  });

  final LifecycleCoordinator? coordinator;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProximityBloc, SensorStreamState<ProximitySample>>(
      builder: (context, state) {
        final bloc = context.read<ProximityBloc>();
        final sample = state.lastSample;
        final near = sample?.near;
        final label = near == null
            ? SensorDemoStrings.noData
            : (near ? ProximityStrings.near : ProximityStrings.far);

        return DsSensorLabTemplate(
          title: ProximityStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: ProximityStrings.title,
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
              eyebrow: 'DETECCIÓN DE PROXIMIDAD',
              title: 'Estado del sensor',
              child: Semantics(
                label: near == null
                    ? SensorDemoStrings.noData
                    : ProximityStrings.semantics(near),
                excludeSemantics: true,
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        near == true
                            ? Icons.sensors
                            : Icons.sensors_off_outlined,
                        size: 56,
                      ),
                      const SizedBox(height: DsSpacing.sm),
                      Text(
                        label,
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
