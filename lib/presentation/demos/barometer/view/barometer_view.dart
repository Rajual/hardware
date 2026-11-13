import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/rules/environment_display.dart';
import '../../../../domain/services/barometer_service.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
import '../../sensor_stream/widgets/sensor_demo_widgets.dart';
import '../bloc/barometer_bloc.dart';

abstract final class BarometerStrings {
  static const String title = 'Barómetro';
  static const String unit = 'hPa';
  static String semantics(String value) => 'Presión atmosférica $value hPa';
}

/// Vista de la demo de barómetro, en hPa con un decimal (Req. 7.2, 7.5, 7.12).
///
/// Requiere un [BarometerBloc] provisto por un ancestro.
class BarometerView extends StatelessWidget {
  const BarometerView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  /// Coordinador de ciclo de vida (Req. 13.1-13.4); `null` lo desactiva.
  final LifecycleCoordinator? coordinator;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BarometerBloc, SensorStreamState<BarometerSample>>(
      builder: (context, state) {
        final bloc = context.read<BarometerBloc>();
        final s = state.lastSample;
        final value = s == null ? null : formatHectopascals(s.hectopascals);
        return DemoScaffold(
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
                    : BarometerStrings.semantics(value),
                excludeSemantics: true,
                child: Center(
                  child: Text(
                    '${value ?? SensorDemoStrings.noData} ${BarometerStrings.unit}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: kMinFontSize + 24,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SensorRateSelector(
                selected: state.rate,
                onSelected: (r) => bloc.add(SensorRateChanged(r)),
              ),
            ],
          ),
        );
      },
    );
  }
}
