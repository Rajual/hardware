import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../domain/rules/sensor_display.dart';
import '../../../../domain/services/magnetometer_service.dart';
import '../../../widgets/demo_lifecycle.dart';
import '../../../widgets/demo_scaffold.dart';
import '../../sensor_stream/widgets/sensor_demo_widgets.dart';
import '../bloc/magnetometer_bloc.dart';

abstract final class MagnetometerStrings {
  static const String title = 'Magnetómetro';
  static const String unit = 'µT';
  static String heading(int degrees) => 'Orientación: $degrees°';
  static String compassSemantics(int degrees) =>
      'Brújula, orientación $degrees grados';
}

/// Vista de la demo de magnetómetro con brújula (Req. 7.2, 7.4, 7.8, 7.12).
///
/// Requiere un [MagnetometerBloc] provisto por un ancestro.
class MagnetometerView extends StatelessWidget {
  const MagnetometerView({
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
    return BlocBuilder<MagnetometerBloc, SensorStreamState<MagnetometerSample>>(
      builder: (context, state) {
        final bloc = context.read<MagnetometerBloc>();
        final s = state.lastSample;
        final degrees = s == null ? null : compassDegrees(s.x, s.y);
        return DemoScaffold(
          title: MagnetometerStrings.title,
          subscriptionActive: state.subscriptionActive,
          lifecycle: DemoLifecycleBinding.forBloc(
            coordinator: coordinator,
            name: MagnetometerStrings.title,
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
              Center(child: BrujulaMagnetometro(degrees: degrees)),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  degrees == null
                      ? SensorDemoStrings.noData
                      : MagnetometerStrings.heading(degrees),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: kMinFontSize + 6,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SensorAxisRow(
                x: s == null ? null : formatAxis(s.x),
                y: s == null ? null : formatAxis(s.y),
                z: s == null ? null : formatAxis(s.z),
                unit: MagnetometerStrings.unit,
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
    final d = degrees;
    if (d == null) return;
    // Pantalla: 0° apunta a la derecha (+X); los grados crecen hacia +Y.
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
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.degrees != degrees || old.ring != ring || old.needle != needle;
}
