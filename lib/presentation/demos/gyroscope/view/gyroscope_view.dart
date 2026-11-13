import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/rules/sensor_display.dart';
import '../../../../domain/services/gyroscope_service.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
import '../../sensor_stream/widgets/sensor_demo_widgets.dart';
import '../bloc/gyroscope_bloc.dart';

abstract final class GyroscopeStrings {
  static const String title = 'Giroscopio';
  static const String unit = 'rad/s';
}

/// Vista de la demo de giroscopio (Req. 7.2, 7.3, 7.8, 7.12).
///
/// Requiere un [GyroscopeBloc] provisto por un ancestro.
class GyroscopeView extends StatelessWidget {
  const GyroscopeView({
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
    return BlocBuilder<GyroscopeBloc, SensorStreamState<GyroscopeSample>>(
      builder: (context, state) {
        final bloc = context.read<GyroscopeBloc>();
        final s = state.lastSample;
        return DemoScaffold(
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
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.error != null)
                SensorErrorBanner(
                  message: state.error!.message,
                  onRetry: () => bloc.add(const SensorRetryRequested()),
                ),
              SensorAxisRow(
                x: s == null ? null : formatAxis(s.x),
                y: s == null ? null : formatAxis(s.y),
                z: s == null ? null : formatAxis(s.z),
                unit: GyroscopeStrings.unit,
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
