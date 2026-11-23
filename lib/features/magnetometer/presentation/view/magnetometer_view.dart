import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/sensor_stream/sensor_display.dart';

import '../bloc/magnetometer_bloc.dart';

abstract final class MagnetometerStrings {
  static const String title = 'Magnetómetro';
  static const String unit = 'µT';
  static String heading(int degrees) => 'Orientación: $degrees°';
  static String compassSemantics(int degrees) =>
      'Brújula, orientación $degrees grados';
}

/// Vista de la demo de magnetómetro con brújula, detector ferromagnético y
/// reto "Cazador Magnético" (Req. 7.2, 7.4, 7.8, 7.12, Stitch Feature 03).
class MagnetometerView extends StatefulWidget {
  const MagnetometerView({
    this.onOpenTheory,
    this.onBack,
    this.coordinator,
    super.key,
  });

  final LifecycleCoordinator? coordinator;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<MagnetometerView> createState() => _MagnetometerViewState();
}

class _MagnetometerViewState extends State<MagnetometerView> {
  bool _missionNorth = false;
  bool _missionSouth = false;
  bool _missionMetal = false;

  void _onSample(MagnetometerSample s) {
    final deg = compassDegrees(s.x, s.y);
    final mag = math.sqrt(s.x * s.x + s.y * s.y + s.z * s.z);
    setState(() {
      if (deg <= 25 || deg >= 335) _missionNorth = true;
      if (deg >= 150 && deg <= 210) _missionSouth = true;
      if (mag.isFinite && mag >= 65) _missionMetal = true;
    });
  }

  void _resetChallenge() {
    setState(() {
      _missionNorth = false;
      _missionSouth = false;
      _missionMetal = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MagnetometerBloc, SensorStreamState<MagnetometerSample>>(
      listenWhen: (a, b) => a.lastSample != b.lastSample,
      listener: (context, state) {
        if (state.lastSample != null) _onSample(state.lastSample!);
      },
      builder: (context, state) {
        final bloc = context.read<MagnetometerBloc>();
        final s = state.lastSample;
        final degrees = s == null ? null : compassDegrees(s.x, s.y);
        final fieldMag = s == null
            ? null
            : math.sqrt(s.x * s.x + s.y * s.y + s.z * s.z);
        final metalDetected =
            fieldMag != null && fieldMag.isFinite && fieldMag >= 70;

        return DsSensorLabTemplate(
          title: MagnetometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: widget.coordinator,
            name: MagnetometerStrings.title,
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
              eyebrow: 'BRÚJULA AZIMUTAL • HALL 3 EJES',
              title: 'Orientación y campo magnético',
              trailing: fieldMag != null && fieldMag.isFinite
                  ? DsBadge(
                      label: metalDetected
                          ? 'Anomalía / Metal'
                          : 'Campo Nominal',
                      tone: metalDetected ? DsTone.warning : DsTone.success,
                      showDot: true,
                    )
                  : null,
              child: Column(
                children: [
                  Center(child: BrujulaMagnetometro(degrees: degrees)),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      degrees == null
                          ? SensorDemoStrings.noData
                          : MagnetometerStrings.heading(degrees),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontSize: kMinFontSize + 6,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  if (fieldMag != null && fieldMag.isFinite) ...[
                    const SizedBox(height: DsSpacing.sm),
                    DsMetricTile(
                      icon: Icons.explore_outlined,
                      label: 'Intensidad total |B|',
                      value: '${fieldMag.toStringAsFixed(1)} µT',
                    ),
                  ],
                  const SizedBox(height: 16),
                  SensorAxisRow(
                    x: s == null ? null : formatAxis(s.x),
                    y: s == null ? null : formatAxis(s.y),
                    z: s == null ? null : formatAxis(s.z),
                    unit: MagnetometerStrings.unit,
                  ),
                ],
              ),
            ),
            DsMissionChecklistCard(
              title: 'Reto Cazador Magnético',
              missions: [
                DsMissionItem(
                  title: '1. Alinear al Norte (0° ± 25°)',
                  subtitle: 'Gira el dispositivo hasta apuntar hacia 0°.',
                  done: _missionNorth,
                ),
                DsMissionItem(
                  title: '2. Barrido al Sur (180° ± 30°)',
                  subtitle: 'Completa media vuelta hasta orientarte al Sur.',
                  done: _missionSouth,
                ),
                DsMissionItem(
                  title: '3. Detector de metales (|B| ≥ 65 µT)',
                  subtitle: 'Acerca un objeto metálico o altavoz al sensor.',
                  done: _missionMetal,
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

/// Brújula: la aguja apunta a [degrees] (0° = +X, crece hacia +Y).
class BrujulaMagnetometro extends StatelessWidget {
  const BrujulaMagnetometro({
    required this.degrees,
    this.size = 220,
    super.key,
  });

  final int? degrees;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: degrees == null
          ? SensorDemoStrings.noData
          : MagnetometerStrings.compassSemantics(degrees!),
      excludeSemantics: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _CompassPainter(
          degrees: degrees,
          ring: scheme.outline,
          needle: scheme.error,
          tail: scheme.onSurface,
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.degrees,
    required this.ring,
    required this.needle,
    required this.tail,
  });

  final int? degrees;
  final Color ring;
  final Color needle;
  final Color tail;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 4;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = ring,
    );
    final tickPaint = Paint()
      ..color = ring.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final outer = center + Offset(math.cos(a), math.sin(a)) * (radius - 2);
      final inner =
          center +
          Offset(math.cos(a), math.sin(a)) * (radius - (i % 3 == 0 ? 12 : 7));
      canvas.drawLine(inner, outer, tickPaint);
    }
    final d = degrees;
    if (d == null) return;
    final angle = -d * math.pi / 180;
    final dir = Offset(math.cos(angle), math.sin(angle));
    canvas.drawLine(
      center,
      center + dir * (radius - 8),
      Paint()
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = needle,
    );
    canvas.drawLine(
      center,
      center - dir * (radius * 0.5),
      Paint()
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = tail,
    );
    canvas.drawCircle(center, 5, Paint()..color = needle);
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.degrees != degrees || old.ring != ring || old.needle != needle;
}
