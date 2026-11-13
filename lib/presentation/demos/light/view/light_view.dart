import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/rules/environment_display.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
import '../../sensor_stream/widgets/sensor_demo_widgets.dart';
import '../bloc/light_bloc.dart';

abstract final class LightStrings {
  static const String title = 'Sensor de luz';
  static const String unit = 'lx';
  static String semantics(String value) => 'Iluminancia $value lux';
}

/// Vista de la demo del sensor de luz (Req. 7.6, 7.7, 7.12).
///
/// Requiere un [LightBloc] provisto por un ancestro.
class LightView extends StatelessWidget {
  const LightView({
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
    return BlocBuilder<LightBloc, SensorStreamState<double>>(
      builder: (context, state) {
        final bloc = context.read<LightBloc>();
        final lux = state.lastSample;
        final value = lux == null ? null : formatLux(lux);
        return DemoScaffold(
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
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.error != null)
                SensorErrorBanner(
                  message: state.error!.message,
                  onRetry: () => bloc.add(const SensorRetryRequested()),
                ),
              Semantics(
                label: value == null
                    ? SensorDemoStrings.noData
                    : LightStrings.semantics(value),
                excludeSemantics: true,
                child: Center(
                  child: Text(
                    '${value ?? SensorDemoStrings.noData} ${LightStrings.unit}',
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
