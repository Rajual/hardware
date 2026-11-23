import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/learning/chart_mapping.dart';
import 'package:hardware/core/sensor_stream/sensor_display.dart';
import 'package:hardware/core/sensor_stream/ui_rate_limiter.dart';
import 'package:hardware/features/accelerometer/presentation/widgets/bubble_level_painter.dart';

import '../../domain/tilt_rules.dart';

/// Nivel de burbuja con el ángulo de inclinación en grados.
///
/// Dibuja con `CustomPaint` dentro de un `RepaintBoundary` y expone una
/// etiqueta semántica que se actualiza como máximo una vez por segundo.
class BubbleLevel extends StatefulWidget {
  const BubbleLevel({
    required this.x,
    required this.y,
    required this.z,
    this.range = 10,
    this.size = 240,
    super.key,
  });

  /// Componentes de aceleración en m/s²; `null` si aún no hay dato.
  final double? x;
  final double? y;
  final double? z;

  /// Valor de eje que corresponde al borde del área.
  final double range;
  final double size;

  @override
  State<BubbleLevel> createState() => _BubbleLevelState();
}

class _BubbleLevelState extends State<BubbleLevel> {
  final UiRateLimiter<String> _limiter = UiRateLimiter<String>(maxPerSecond: 1);
  String _label = waitingLabel;

  static const String waitingLabel = 'Nivel de burbuja: esperando datos';

  bool get _hasData =>
      widget.x != null &&
      widget.y != null &&
      widget.z != null &&
      widget.x!.isFinite &&
      widget.y!.isFinite &&
      widget.z!.isFinite;

  double get _angle =>
      _hasData ? tiltAngleDegrees(widget.x!, widget.y!, widget.z!) : 0;

  String get _angleText => '${_angle.round()}°';

  String get _summary =>
      _hasData ? 'Nivel de burbuja: inclinación $_angleText' : waitingLabel;

  void _refreshLabel() {
    final next = _summary;
    if (next == _label) return;
    final out = _limiter.accept([Timestamped(next, DateTime.now())]);
    if (out.isNotEmpty) _label = next;
  }

  @override
  Widget build(BuildContext context) {
    _refreshLabel();
    final scheme = Theme.of(context).colorScheme;
    final offset = _hasData
        ? bubbleRadiusFraction(widget.x!, widget.y!, widget.range)
        : const IndicatorOffset(0, 0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: _label,
          image: true,
          excludeSemantics: true,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: BubbleLevelPainter(
                dx: offset.dx,
                dy: offset.dy,
                hasData: _hasData,
                ringColor: scheme.primary,
                gridColor: scheme.outline,
                bubbleColor: scheme.primary,
                bubbleBorderColor: scheme.onSurface,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        ExcludeSemantics(
          child: Text(
            _hasData ? 'Inclinación: $_angleText' : '--',
            key: const Key('bubble_angle'),
            style: const TextStyle(fontSize: kMinFontSize + 2),
          ),
        ),
      ],
    );
  }
}
