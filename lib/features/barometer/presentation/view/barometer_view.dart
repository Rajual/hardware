import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/sensor_stream/environment_display.dart';

import '../bloc/barometer_bloc.dart';

abstract final class BarometerStrings {
  static const String title = 'Barómetro';
  static const String unit = 'hPa';
  static String semantics(String value) => 'Presión atmosférica $value hPa';
}

/// Vista de la demo de barómetro en hPa con altímetro diferencial y reto
/// interactivo (Req. 7.2, 7.5, 7.12, Stitch Feature 04).
class BarometerView extends StatefulWidget {
  const BarometerView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final LifecycleCoordinator? coordinator;

  @override
  State<BarometerView> createState() => _BarometerViewState();
}

class _BarometerViewState extends State<BarometerView> {
  double? _referenceHpa;
  bool _missionBase = false;
  bool _missionTare = false;
  bool _missionDelta = false;

  static double _estimateAltitudeMeters(double hPa) {
    if (!hPa.isFinite || hPa <= 0) return 0;
    return 44330.0 * (1.0 - math.pow(hPa / 1013.25, 0.19029495));
  }

  void _onSample(BarometerSample s) {
    if (!s.hectopascals.isFinite) return;
    setState(() {
      _missionBase = true;
      if (_referenceHpa != null &&
          (s.hectopascals - _referenceHpa!).abs() >= 0.2) {
        _missionDelta = true;
      }
    });
  }

  void _setZeroAltitude(double? currentHpa) {
    if (currentHpa == null || !currentHpa.isFinite) return;
    setState(() {
      _referenceHpa = currentHpa;
      _missionTare = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BarometerBloc, SensorStreamState<BarometerSample>>(
      listenWhen: (a, b) => a.lastSample != b.lastSample,
      listener: (context, state) {
        if (state.lastSample != null) _onSample(state.lastSample!);
      },
      builder: (context, state) {
        final bloc = context.read<BarometerBloc>();
        final s = state.lastSample;
        final hpa = s?.hectopascals;
        final value = s == null ? null : formatHectopascals(s.hectopascals);
        final alt = hpa != null && hpa.isFinite
            ? _estimateAltitudeMeters(hpa)
            : null;
        final refAlt = _referenceHpa != null
            ? _estimateAltitudeMeters(_referenceHpa!)
            : null;
        final deltaAlt = (alt != null && refAlt != null) ? alt - refAlt : null;

        return DsSensorLabTemplate(
          title: BarometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: widget.coordinator,
            name: BarometerStrings.title,
            bloc: bloc,
            isActive: (s) => s.subscriptionActive,
            pause: () => bloc.add(const SensorPaused()),
            resume: () => bloc.add(const SensorResumed()),
            errorOf: (s) => s.error,
          ),
          onOpenTheory: widget.onOpenTheory,
          onBack: widget.onBack,
          sections: [
            if (state.error != null)
              SensorErrorBanner(
                message: state.error!.message,
                onRetry: () => bloc.add(const SensorRetryRequested()),
              ),
            DsSectionCard(
              eyebrow: 'PRESIÓN ATMOSFÉRICA • ALTÍMETRO',
              title: 'Barómetro piezoresistivo',
              footer: hpa != null
                  ? DsActionButton(
                      key: const Key('barometer_tare_button'),
                      label: 'Fijar Nivel 0 m (Tara)',
                      icon: Icons.vertical_align_center,
                      variant: DsButtonVariant.secondary,
                      onPressed: () => _setZeroAltitude(hpa),
                    )
                  : null,
              child: Column(
                children: [
                  Semantics(
                    label: value == null
                        ? SensorDemoStrings.noData
                        : BarometerStrings.semantics(value),
                    excludeSemantics: true,
                    child: Center(
                      child: Text(
                        '${value ?? SensorDemoStrings.noData} ${BarometerStrings.unit}',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(
                              fontSize: kMinFontSize + 24,
                              fontWeight: FontWeight.w700,
                              fontFeatures: DsTypography.tabularFigures,
                            ),
                      ),
                    ),
                  ),
                  if (alt != null) ...[
                    const SizedBox(height: DsSpacing.md),
                    Wrap(
                      spacing: DsSpacing.sm,
                      runSpacing: DsSpacing.sm,
                      children: [
                        DsMetricTile(
                          icon: Icons.terrain,
                          label: 'Altitud est. s.n.m.',
                          value: '${alt.toStringAsFixed(1)} m',
                        ),
                        DsMetricTile(
                          icon: Icons.swap_vert,
                          label: 'Δ Altitud relativa',
                          value: deltaAlt != null
                              ? '${deltaAlt >= 0 ? '+' : ''}${deltaAlt.toStringAsFixed(1)} m'
                              : '0.0 m',
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            DsMissionChecklistCard(
              title: 'Reto Altímetro Diferencial',
              missions: [
                DsMissionItem(
                  title: '1. Capturar presión base',
                  subtitle: 'Recibe la primera muestra válida en hPa.',
                  done: _missionBase,
                ),
                DsMissionItem(
                  title: '2. Fijar cota de referencia (Nivel 0 m)',
                  subtitle: 'Pulsa "Fijar Nivel 0 m" para calibrar tu altura actual.',
                  done: _missionTare,
                ),
                DsMissionItem(
                  title: '3. Detectar variación barométrica (≥ 0.2 hPa)',
                  subtitle: 'Eleva o baja el móvil para medir el cambio de columna de aire.',
                  done: _missionDelta,
                ),
              ],
            ),
            SensorRateSelector(
              selected: state.rate,
              onSelected: (r) => bloc.add(SensorRateChanged(r)),
            ),
          ],
        );
      },
    );
  }
}
