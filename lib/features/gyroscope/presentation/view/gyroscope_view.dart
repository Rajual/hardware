import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/sensor_stream/sensor_display.dart';

import '../bloc/gyroscope_bloc.dart';

abstract final class GyroscopeStrings {
  static const String title = 'Giroscopio';
  static const String unit = 'rad/s';
}

/// Vista de la demo de giroscopio (Req. 7.2, 7.3, 7.8, 7.12,
/// Stitch Feature 02: Horizonte Angular + Reto de Control Angular).
class GyroscopeView extends StatefulWidget {
  const GyroscopeView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final LifecycleCoordinator? coordinator;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<GyroscopeView> createState() => _GyroscopeViewState();
}

class _GyroscopeViewState extends State<GyroscopeView> {
  double _peakOmega = 0;
  bool _missionSteady = false;
  bool _missionControlled = false;
  bool _missionBurst = false;

  void _onSample(GyroscopeSample s) {
    final omega = math.sqrt(s.x * s.x + s.y * s.y + s.z * s.z);
    if (!omega.isFinite) return;
    setState(() {
      if (omega > _peakOmega) _peakOmega = omega;
      if (omega < 0.25) _missionSteady = true;
      if (omega >= 1.5) _missionControlled = true;
      if (omega >= 3.5) _missionBurst = true;
    });
  }

  void _resetChallenge() {
    setState(() {
      _peakOmega = 0;
      _missionSteady = false;
      _missionControlled = false;
      _missionBurst = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<GyroscopeBloc, SensorStreamState<GyroscopeSample>>(
      listenWhen: (a, b) => a.lastSample != b.lastSample,
      listener: (context, state) {
        if (state.lastSample != null) _onSample(state.lastSample!);
      },
      builder: (context, state) {
        final bloc = context.read<GyroscopeBloc>();
        final s = state.lastSample;
        final omega = s == null
            ? null
            : math.sqrt(s.x * s.x + s.y * s.y + s.z * s.z);

        return DsSensorLabTemplate(
          title: GyroscopeStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: widget.coordinator,
            name: GyroscopeStrings.title,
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
              eyebrow: 'VELOCIDAD ANGULAR • MEMS',
              title: 'Horizonte giroscópico 3 ejes',
              trailing: omega != null && omega.isFinite
                  ? DsBadge(
                      label: '${omega.toStringAsFixed(2)} rad/s',
                      tone: omega >= 1.5 ? DsTone.info : DsTone.success,
                      showDot: true,
                    )
                  : null,
              child: Column(
                children: [
                  SizedBox(
                    width: 190,
                    height: 190,
                    child: CustomPaint(
                      painter: _GyroHorizonPainter(
                        x: s?.x ?? 0,
                        y: s?.y ?? 0,
                        z: s?.z ?? 0,
                        accent: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: DsSpacing.md),
                  SensorAxisRow(
                    x: s == null ? null : formatAxis(s.x),
                    y: s == null ? null : formatAxis(s.y),
                    z: s == null ? null : formatAxis(s.z),
                    unit: GyroscopeStrings.unit,
                  ),
                  const SizedBox(height: DsSpacing.md),
                  Wrap(
                    spacing: DsSpacing.sm,
                    runSpacing: DsSpacing.sm,
                    children: [
                      DsMetricTile(
                        icon: Icons.rotate_right,
                        label: 'Magnitud |ω|',
                        value: omega != null && omega.isFinite
                            ? '${omega.toStringAsFixed(2)} rad/s'
                            : SensorDemoStrings.noData,
                      ),
                      DsMetricTile(
                        icon: Icons.bolt,
                        label: 'Pico |ω| sesión',
                        value: _peakOmega > 0
                            ? '${_peakOmega.toStringAsFixed(2)} rad/s'
                            : SensorDemoStrings.noData,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            DsMissionChecklistCard(
              title: 'Reto de Control Angular',
              missions: [
                DsMissionItem(
                  title: '1. Estabilidad giroscópica (< 0.25 rad/s)',
                  subtitle: 'Mantén el dispositivo quieto sin rotación.',
                  done: _missionSteady,
                ),
                DsMissionItem(
                  title: '2. Giro controlado (≥ 1.5 rad/s)',
                  subtitle: 'Rota la muñeca suavemente en cualquier eje.',
                  done: _missionControlled,
                ),
                DsMissionItem(
                  title: '3. Ráfaga rápida (≥ 3.5 rad/s)',
                  subtitle: 'Realiza un giro rápido para alcanzar alta velocidad angular.',
                  done: _missionBurst,
                ),
              ],
              footer: DsActionButton(
                label: 'Reiniciar reto',
                icon: Icons.replay,
                variant: DsButtonVariant.secondary,
                onPressed: _resetChallenge,
              ),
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

class _GyroHorizonPainter extends CustomPainter {
  const _GyroHorizonPainter({
    required this.x,
    required this.y,
    required this.z,
    required this.accent,
  });

  final double x;
  final double y;
  final double z;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFF0F172A),
    );
    final gridPaint = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, radius, gridPaint);
    canvas.drawCircle(center, radius * 0.65, gridPaint);
    canvas.drawCircle(center, radius * 0.3, gridPaint);
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      gridPaint,
    );

    final dx = (y.isFinite ? y : 0.0).clamp(-5.0, 5.0) / 5.0;
    final dy = (x.isFinite ? x : 0.0).clamp(-5.0, 5.0) / 5.0;
    final target = center + Offset(dx * radius * 0.75, dy * radius * 0.75);

    canvas.drawLine(
      center,
      target,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      target,
      9,
      Paint()..color = const Color(0xFF10B981),
    );
  }

  @override
  bool shouldRepaint(_GyroHorizonPainter old) =>
      old.x != x || old.y != y || old.z != z;
}
