import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/learning/failure_rules.dart';
import 'package:hardware/core/learning/interpretation.dart';
import 'package:hardware/core/learning/light_rules.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/sensor_stream/environment_display.dart';
import 'package:hardware/features/light_sensor/presentation/widgets/level_meter.dart';

import '../bloc/light_bloc.dart';

abstract final class LightStrings {
  static const String title = 'Sensor de luz';
  static const String unit = 'lx';
  static String semantics(String value) => 'Iluminancia $value lux';
}

/// Vista de la demo interactiva del sensor de luz (Req. 7.6, 7.7, 7.12,
/// Stitch Feature 05: Fotómetro Óptico + Registro Mín/Máx Lux).
class LightView extends StatefulWidget {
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
  State<LightView> createState() => _LightViewState();
}

class _LightViewState extends State<LightView> {
  bool _challengeStarted = false;
  double? _minLux;
  double? _maxLux;

  void _onSample(double lux) {
    if (!lux.isFinite || lux < 0) return;
    setState(() {
      if (_minLux == null || lux < _minLux!) _minLux = lux;
      if (_maxLux == null || lux > _maxLux!) _maxLux = lux;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LightBloc, SensorStreamState<double>>(
      listenWhen: (a, b) => a.lastSample != b.lastSample,
      listener: (context, state) {
        if (state.lastSample != null) _onSample(state.lastSample!);
      },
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

        return DemoScaffold(
          title: LightStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: widget.coordinator,
            name: LightStrings.title,
            bloc: bloc,
            isActive: (s) => s.subscriptionActive,
            pause: () => bloc.add(const SensorPaused()),
            resume: () => bloc.add(const SensorResumed()),
            errorOf: (s) => s.error,
          ),
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (state.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: FailureExplainer(
                      explanation: explainFailure(state.error!),
                      technicalDetail: state.error!.message,
                      onRetry: () => bloc.add(const SensorRetryRequested()),
                    ),
                  ),
                Semantics(
                  container: true,
                  label: value == null
                      ? SensorDemoStrings.noData
                      : LightStrings.semantics(value),
                  excludeSemantics: true,
                  child: Center(
                    child: Text(
                      '${value ?? SensorDemoStrings.noData} ${LightStrings.unit}',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: kMinFontSize + 24,
                        fontWeight: FontWeight.w700,
                        fontFeatures: DsTypography.tabularFigures,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                LevelMeter(
                  title: 'Iluminancia',
                  fraction: lux == null
                      ? null
                      : (lux / 2000).clamp(0.0, 1.0),
                  valueText: value == null
                      ? ''
                      : '$value ${LightStrings.unit}',
                  categoryText: lux == null ? '' : catName,
                ),
                const SizedBox(height: 12),
                SensorRateSelector(
                  selected: state.rate,
                  onSelected: (rate) => bloc.add(SensorRateChanged(rate)),
                ),
                const SizedBox(height: 12),
                if (!_challengeStarted)
                  Center(
                    child: OutlinedButton(
                      key: const Key('challenge_start'),
                      onPressed: () =>
                          setState(() => _challengeStarted = true),
                      child: const Text(
                        'Iniciar reto',
                        style: TextStyle(fontSize: kMinFontSize),
                      ),
                    ),
                  )
                else
                  Center(
                    child: Text(
                      'Categoría: $catName',
                      key: const Key('light_category_announcement'),
                      style: const TextStyle(fontSize: kMinFontSize),
                    ),
                  ),
                if (_minLux != null && _maxLux != null) ...[
                  const SizedBox(height: 16),
                  DsSectionCard(
                    eyebrow: 'TELEMETRÍA DE SESIÓN • FOTÓMETRO',
                    title: 'Rango lumínico registrado',
                    child: Text(
                      'Rango: ${formatLux(_minLux!)} – ${formatLux(_maxLux!)} lx',
                      style: const TextStyle(
                        fontSize: kMinFontSize,
                        fontFeatures: DsTypography.tabularFigures,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
