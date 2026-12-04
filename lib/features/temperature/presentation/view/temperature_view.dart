import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../../domain/temperature_sample.dart';
import '../../domain/temperature_service.dart';
import '../bloc/temperature_cubit.dart';

abstract final class TemperatureStrings {
  static const String title = 'Temperatura';
  static const String refresh = 'Actualizar';
  static const String loading = 'Consultando sensores térmicos…';
  static const String unavailable = 'No expuesto por el SO';
  static const String webBlockedCelsius =
      'Bloqueado por sandbox del navegador (solo °C en nativo)';
}

class TemperatureView extends StatelessWidget {
  const TemperatureView({
    required this.createCubit,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  final TemperatureCubit Function() createCubit;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TemperatureCubit>(
      create: (_) => createCubit()..refresh(),
      child: BlocBuilder<TemperatureCubit, TemperatureState>(
        builder: (context, state) => DsActionDemoTemplate(
          title: TemperatureStrings.title,
          onOpenTheory: onOpenTheory,
          onBack: onBack,
          body: _TemperatureBody(state: state),
        ),
      ),
    );
  }
}

class _TemperatureBody extends StatelessWidget {
  const _TemperatureBody({required this.state});

  final TemperatureState state;

  @override
  Widget build(BuildContext context) {
    final telemetry = _buildTelemetrySection(context);
    final comparison = _MechanismComparisonCard();

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: telemetry),
                const SizedBox(width: DsSpacing.lg),
                Expanded(flex: 2, child: comparison),
              ],
            ),
          );
        }

        return ListView(
          padding: DsSpacing.pagePadding,
          children: [
            telemetry,
            const SizedBox(height: DsSpacing.md),
            comparison,
          ],
        );
      },
    );
  }

  Widget _buildTelemetrySection(BuildContext context) {
    final sample = state.sample;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<TemperatureMechanism>(
          segments: const [
            ButtonSegment(
              value: TemperatureMechanism.auto,
              label: Text('Automático'),
              icon: Icon(Icons.auto_awesome, size: 16),
            ),
            ButtonSegment(
              value: TemperatureMechanism.ffi,
              label: Text('dart:ffi'),
              icon: Icon(Icons.memory, size: 16),
            ),
            ButtonSegment(
              value: TemperatureMechanism.channel,
              label: Text('MethodChannel'),
              icon: Icon(Icons.swap_horiz, size: 16),
            ),
          ],
          selected: {state.mechanism},
          onSelectionChanged: (s) =>
              context.read<TemperatureCubit>().selectMechanism(s.first),
        ),
        const SizedBox(height: DsSpacing.md),
        if (state.loading && sample == null)
          const DsEmptyState(
            message: TemperatureStrings.loading,
            icon: Icons.thermostat,
          ),
        if (sample != null) ...[
          DsTelemetryPanel(
            title: 'Lectura térmica actual',
            trailing: _thermalBadge(sample.thermalState),
            children: [
              DsKeyValueRow(
                icon: Icons.thermostat_outlined,
                label: 'Temperatura',
                value: sample.celsius != null
                    ? '${sample.celsius!.toStringAsFixed(1)} °C'
                    : (sample.source == TemperatureSource.webComputePressure
                          ? TemperatureStrings.webBlockedCelsius
                          : TemperatureStrings.unavailable),
              ),
              DsKeyValueRow(
                icon: Icons.speed,
                label: 'Estado térmico',
                value: _stateLabel(sample.thermalState),
              ),
              DsKeyValueRow(
                icon: Icons.layers_outlined,
                label: 'Mecanismo / Fuente',
                value: _sourceLabel(sample.source),
              ),
              if (sample.latencyMicros != null)
                DsKeyValueRow(
                  icon: Icons.timer_outlined,
                  label: 'Latencia de llamada',
                  value: '${sample.latencyMicros} µs',
                ),
            ],
          ),
          const SizedBox(height: DsSpacing.md),
        ],
        if (state.failure != null) ...[
          DsBanner(message: state.failure!.message, tone: DsTone.warning),
          const SizedBox(height: DsSpacing.md),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: DsActionButton(
            label: TemperatureStrings.refresh,
            icon: Icons.refresh,
            onPressed: () => context.read<TemperatureCubit>().refresh(),
          ),
        ),
      ],
    );
  }

  DsBadge _thermalBadge(DeviceThermalState s) => switch (s) {
    DeviceThermalState.nominal => const DsBadge(
      label: 'Nominal',
      tone: DsTone.success,
      showDot: true,
    ),
    DeviceThermalState.fair => const DsBadge(
      label: 'Tibia',
      tone: DsTone.warning,
      showDot: true,
    ),
    DeviceThermalState.serious || DeviceThermalState.critical => const DsBadge(
      label: 'Alta',
      tone: DsTone.danger,
      showDot: true,
    ),
    DeviceThermalState.unknown => const DsBadge(
      label: 'Desconocido',
      tone: DsTone.neutral,
    ),
  };

  String _stateLabel(DeviceThermalState s) => switch (s) {
    DeviceThermalState.nominal => 'Nominal (óptimo)',
    DeviceThermalState.fair => 'Tibia (carga moderada)',
    DeviceThermalState.serious => 'Elevada (throttling)',
    DeviceThermalState.critical => 'Crítica',
    DeviceThermalState.unknown => 'No determinado',
  };

  String _sourceLabel(TemperatureSource src) => switch (src) {
    TemperatureSource.batterySensor => 'MethodChannel · BatteryManager (Android)',
    TemperatureSource.ambientSensor => 'MethodChannel · Sensor ambiental',
    TemperatureSource.thermalZoneFfi => 'dart:ffi · C sysfs thermal_zone',
    TemperatureSource.processInfoThermal => 'MethodChannel · ProcessInfo (Apple)',
    TemperatureSource.webComputePressure => 'Web · W3C Compute Pressure API',
  };
}

class _MechanismComparisonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const DsTelemetryPanel(
      title: 'Separación: FFI vs MethodChannel vs Web',
      children: [
        DsKeyValueRow(
          icon: Icons.memory,
          label: '1. dart:ffi (temperature_ffi_datasource.dart)',
          value:
              'Llamada síncrona directa a C (temperature.c) sin serialización. '
              'Lee /sys/class/thermal en Linux (°C reales).',
        ),
        DsKeyValueRow(
          icon: Icons.swap_horiz,
          label: '2. MethodChannel (temperature_channel_datasource.dart)',
          value:
              'Mensajería asíncrona con StandardMessageCodec hacia Kotlin '
              '(BatteryManager) y Swift (ProcessInfo.thermalState).',
        ),
        DsKeyValueRow(
          icon: Icons.language,
          label: '3. Web JS Interop (temperature_web_datasource.dart)',
          value:
              'Usa PressureObserver (W3C Compute Pressure). Los navegadores '
              'bloquean °C físicos por privacidad.',
        ),
      ],
    );
  }
}
