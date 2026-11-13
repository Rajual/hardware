import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/services/battery_service.dart';
import '../../../widgets/demo_scaffold.dart';
import '../bloc/battery_bloc.dart';

/// Textos en español de la demo de batería.
abstract final class BatteryStrings {
  static const String title = 'Batería';
  static const String level = 'Nivel de batería';
  static const String charge = 'Estado de carga';
  static const String waiting = 'Leyendo batería…';
  static const String retry = 'Reintentar';

  static String percent(int level) => '$level %';

  static String chargeLabel(BatteryChargeState s) => switch (s) {
    BatteryChargeState.charging => 'Cargando',
    BatteryChargeState.discharging => 'Descargando',
    BatteryChargeState.full => 'Llena',
    BatteryChargeState.unknown => 'Desconocido',
  };
}

/// Página de la demo de batería: crea y libera el [BatteryBloc] (Req. 10.14).
class BatteryDemoPage extends StatelessWidget {
  const BatteryDemoPage({
    required this.service,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  final BatteryService service;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BatteryBloc>(
      create: (_) => BatteryBloc(service: service)..add(const BatteryStarted()),
      child: BatteryView(onOpenTheory: onOpenTheory, onBack: onBack),
    );
  }
}

class BatteryView extends StatelessWidget {
  const BatteryView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BatteryBloc, BatteryState>(
      builder: (context, state) {
        final scheme = Theme.of(context).colorScheme;
        final level = state.level;
        return DemoScaffold(
          title: BatteryStrings.title,
          subscriptionActive: state.subscribed,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.errorMessage != null)
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    color: scheme.errorContainer,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.errorMessage!,
                          style: TextStyle(color: scheme.onErrorContainer),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => context.read<BatteryBloc>().add(
                            const BatteryStarted(),
                          ),
                          icon: const Icon(Icons.refresh),
                          label: const Text(BatteryStrings.retry),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (level == null)
                const Text(BatteryStrings.waiting)
              else
                Semantics(
                  label:
                      '${BatteryStrings.level}: ${BatteryStrings.percent(level)}. '
                      '${BatteryStrings.charge}: '
                      '${BatteryStrings.chargeLabel(state.charge)}',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(
                        BatteryStrings.percent(level),
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: level / 100),
                      const SizedBox(height: 16),
                      Text(
                        '${BatteryStrings.charge}: '
                        '${BatteryStrings.chargeLabel(state.charge)}',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
