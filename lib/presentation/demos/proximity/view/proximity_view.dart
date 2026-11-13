import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
import '../../sensor_stream/widgets/sensor_demo_widgets.dart';
import '../bloc/proximity_bloc.dart';

abstract final class ProximityStrings {
  static const String title = 'Sensor de proximidad';
  static const String near = 'Cerca';
  static const String far = 'Lejos';
  static String semantics(bool near) =>
      near ? 'Objeto cercano' : 'Ningún objeto cercano';
}

/// Vista de la demo del sensor de proximidad (Req. 7.6, 7.7, 7.12).
///
/// Requiere un [ProximityBloc] provisto por un ancestro.
class ProximityView extends StatelessWidget {
  const ProximityView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  /// Coordinador de ciclo de vida (Req. 13.1-13.4); `null` lo desactiva.
  final LifecycleCoordinator? coordinator;

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProximityBloc, SensorStreamState<bool>>(
      builder: (context, state) {
        final bloc = context.read<ProximityBloc>();
        final near = state.lastSample;
        return DemoScaffold(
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
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.error != null)
                SensorErrorBanner(
                  message: state.error!.message,
                  onRetry: () => bloc.add(const SensorRetryRequested()),
                ),
              Semantics(
                label: near == null
                    ? SensorDemoStrings.noData
                    : ProximityStrings.semantics(near),
                excludeSemantics: true,
                child: Center(
                  child: Text(
                    near == null
                        ? SensorDemoStrings.noData
                        : (near ? ProximityStrings.near : ProximityStrings.far),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: kMinFontSize + 24,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
