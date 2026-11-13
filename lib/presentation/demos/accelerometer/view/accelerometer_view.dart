import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/entities/accel_sample.dart';
import '../../../../domain/entities/sampling_rate.dart';
import '../../../../domain/rules/sensor_display.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
import '../bloc/accelerometer_bloc.dart';
import '../widgets/indicador_acelerometro.dart';

/// Textos en español de la demo de acelerómetro.
abstract final class AccelerometerStrings {
  static const String title = 'Acelerómetro';
  static const String rateLabel = 'Frecuencia de muestreo';
  static const String retry = 'Reintentar';
  static const String retryHint = 'Reintentar la suscripción al acelerómetro';
  static const String noData = '--';
  static String rate(SamplingRate r) => switch (r) {
    SamplingRate.game => 'Juego (20 ms)',
    SamplingRate.ui => 'Interfaz (66 ms)',
    SamplingRate.normal => 'Normal (200 ms)',
  };
}

/// Vista de la demo de acelerómetro (Req. 4.2, 4.3, 4.4, 4.6, 4.7, 18.3).
///
/// Requiere un [AccelerometerBloc] provisto por un ancestro.
class AccelerometerView extends StatelessWidget {
  const AccelerometerView({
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
    return BlocBuilder<AccelerometerBloc, AccelerometerState>(
      builder: (context, state) {
        final bloc = context.read<AccelerometerBloc>();
        return DemoScaffold(
          title: AccelerometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: AccelerometerStrings.title,
            bloc: bloc,
            isActive: (s) => s.subscriptionActive,
            pause: () => bloc.add(const AccelPaused()),
            resume: () => bloc.add(const AccelResumed()),
            errorOf: (s) => s.error,
          ),
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.error != null)
                _ErrorBanner(
                  message: state.error!.message,
                  onRetry: () => bloc.add(const AccelRetryRequested()),
                ),
              _AxisValues(sample: state.lastSample),
              const SizedBox(height: 16),
              Center(child: IndicadorAcelerometro(sample: state.lastSample)),
              const SizedBox(height: 16),
              _RateSelector(
                selected: state.rate,
                onSelected: (r) => bloc.add(AccelRateChanged(r)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AxisValues extends StatelessWidget {
  const _AxisValues({required this.sample});

  final AccelSample? sample;

  @override
  Widget build(BuildContext context) {
    String fmt(double? v) =>
        v == null ? AccelerometerStrings.noData : formatAxis(v);
    final s = sample;
    final style = Theme.of(
      context,
    ).textTheme.titleLarge?.copyWith(fontSize: kMinFontSize + 4);
    // El anuncio semántico lo gestiona el indicador (máx. 1 por segundo).
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text('X: ${fmt(s?.x)}', style: style),
          Text('Y: ${fmt(s?.y)}', style: style),
          Text('Z: ${fmt(s?.z)}', style: style),
        ],
      ),
    );
  }
}

class _RateSelector extends StatelessWidget {
  const _RateSelector({required this.selected, required this.onSelected});

  final SamplingRate selected;
  final ValueChanged<SamplingRate> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AccelerometerStrings.rateLabel,
          style: TextStyle(fontSize: kMinFontSize),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in SamplingRate.values)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: ChoiceChip(
                  label: Text(
                    AccelerometerStrings.rate(r),
                    style: const TextStyle(fontSize: kMinFontSize),
                  ),
                  selected: r == selected,
                  onSelected: (_) => onSelected(r),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(
                  fontSize: kMinFontSize,
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              button: true,
              hint: AccelerometerStrings.retryHint,
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text(AccelerometerStrings.retry),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
