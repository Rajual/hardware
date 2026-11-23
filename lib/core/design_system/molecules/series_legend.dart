import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/viz_palette.dart';

/// Leyenda de una gráfica: muestra de trazo (color y patrón) y nombre.
///
/// Cada entrada es un nodo semántico con el nombre y el patrón en texto, para
/// que no dependa solo del color (Req. 9.11, 15.5).
class Legend extends StatelessWidget {
  const Legend({required this.labels, required this.palette, super.key});

  final List<String> labels;
  final VizPalette palette;

  static String patternName(StrokePattern p) {
    switch (p) {
      case StrokePattern.solid:
        return 'línea continua';
      case StrokePattern.dashed:
        return 'línea discontinua';
      case StrokePattern.dotted:
        return 'línea punteada';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (var i = 0; i < labels.length; i++)
          Semantics(
            container: true,
            label: '${labels[i]}, ${patternName(palette.styleFor(i).pattern)}',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size(32, 16),
                  painter: _SwatchPainter(palette.styleFor(i)),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    labels[i],
                    style: const TextStyle(fontSize: kMinFontSize),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SwatchPainter extends CustomPainter {
  _SwatchPainter(this.style);

  final SeriesStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = style.color
      ..strokeWidth = 3
      ..strokeCap = style.pattern == StrokePattern.dotted
          ? StrokeCap.round
          : StrokeCap.butt;
    final y = size.height / 2;
    switch (style.pattern) {
      case StrokePattern.solid:
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      case StrokePattern.dashed:
        for (var x = 0.0; x < size.width; x += 16) {
          canvas.drawLine(
            Offset(x, y),
            Offset((x + 10).clamp(0, size.width), y),
            paint,
          );
        }
      case StrokePattern.dotted:
        for (var x = 2.0; x < size.width; x += 8) {
          canvas.drawCircle(Offset(x, y), 1.5, paint);
        }
    }
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.style.color != style.color || old.style.pattern != style.pattern;
}
