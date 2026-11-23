import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../../domain/battery_service.dart';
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

enum _DrainProfile { low5Hz, ui20Hz, high50HzGps }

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

class BatteryView extends StatefulWidget {
  const BatteryView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<BatteryView> createState() => _BatteryViewState();
}

class _BatteryViewState extends State<BatteryView> {
  _DrainProfile _profile = _DrainProfile.ui20Hz;

  static int _currentMa(_DrainProfile p) => switch (p) {
    _DrainProfile.low5Hz => 18,
    _DrainProfile.ui20Hz => 52,
    _DrainProfile.high50HzGps => 185,
  };

  static String _profileLabel(_DrainProfile p) => switch (p) {
    _DrainProfile.low5Hz => '5 Hz (Ahorro)',
    _DrainProfile.ui20Hz => '20 Hz (Interfaz)',
    _DrainProfile.high50HzGps => '50 Hz + GPS',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BatteryBloc, BatteryState>(
      builder: (context, state) {
        final level = state.level;
        final ma = _currentMa(_profile);
        final capacityMah = 4500.0 * ((level ?? 80) / 100.0);
        final estHours = capacityMah / ma;

        return DsSensorLabTemplate(
          title: BatteryStrings.title,
          subscriptionActive: state.subscribed,
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          sections: [
            if (state.errorMessage != null)
              DsBanner(
                message: state.errorMessage!,
                messageKey: const Key('battery_error'),
                tone: DsTone.danger,
                actions: [
                  DsActionButton(
                    key: const Key('battery_retry'),
                    label: BatteryStrings.retry,
                    icon: Icons.refresh,
                    onPressed: () => context
                        .read<BatteryBloc>()
                        .add(const BatteryStarted()),
                  ),
                ],
              ),
            DsSectionCard(
              eyebrow: 'TELEMETRÍA ENERGÉTICA • CELDA LI-ION',
              title: BatteryStrings.level,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DsHeroReadout(
                    value: level == null
                        ? BatteryStrings.waiting
                        : BatteryStrings.percent(level),
                    valueKey: const Key('battery_level'),
                  ),
                  const SizedBox(height: DsSpacing.md),
                  DsProgressBar(
                    barKey: const Key('battery_progress'),
                    value: level == null
                        ? null
                        : (level / 100).clamp(0.0, 1.0),
                    semanticsLabel: BatteryStrings.level,
                  ),
                ],
              ),
            ),
            DsTelemetryPanel(
              title: BatteryStrings.charge,
              children: [
                Text(
                  BatteryStrings.chargeLabel(state.charge),
                  key: const Key('battery_charge'),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
            DsSectionCard(
              eyebrow: 'SIMULADOR DE IMPACTO POR MUESTREO',
              title: 'Estimador de autonomía de sensores',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DsChipSelector<_DrainProfile>(
                    label: 'Perfil de carga de hardware',
                    options: _DrainProfile.values,
                    selected: _profile,
                    labelOf: _profileLabel,
                    onSelected: (p) => setState(() => _profile = p),
                  ),
                  const SizedBox(height: DsSpacing.md),
                  Wrap(
                    spacing: DsSpacing.sm,
                    runSpacing: DsSpacing.sm,
                    children: [
                      DsMetricTile(
                        icon: Icons.electric_bolt,
                        label: 'Corriente est.',
                        value: '~$ma mA',
                      ),
                      DsMetricTile(
                        icon: Icons.schedule,
                        label: 'Autonomía est.',
                        value: '${estHours.toStringAsFixed(1)} h',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
