import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/viz_palette.dart';
import 'package:hardware/features/gps/domain/trail_rules.dart';

/// Dibuja el rastro relativo en metros con una escala visible (Req. 9.5).
///
/// No usa mapas, teselas ni red (Req. 9.8). Repinta solo cuando cambia
/// [version].
class TrailPainter extends CustomPainter {
  TrailPainter({
    required this.points,
    required this.version,
    required this.palette,
    this.emptyText = 'Sin datos',
    this.textScaler = TextScaler.noScaling,
    this.textDirection = TextDirection.ltr,
  });

  final List<TrailPoint> points;
  final int version;
  final VizPalette palette;
  final String emptyText;
  final TextScaler textScaler;
  final TextDirection textDirection;

  static const double _pad = 16;
  static const double _minExtentMeters = 10;
  static const List<double> _niceMeters = [
    1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, //
  ];

  /// Extensión (metros) que cubre medio lado del área de dibujo.
  static double extentMeters(List<TrailPoint> points) {
    var m = _minExtentMeters;
    for (final p in points) {
      m = math.max(m, math.max(p.x.abs(), p.y.abs()));
    }
    return m * 1.1;
  }

  /// Longitud "redonda" de la barra de escala que cabe en [maxMeters].
  static double scaleBarMeters(double maxMeters) {
    var best = _niceMeters.first;
    for (final n in _niceMeters) {
      if (n <= maxMeters) best = n;
    }
    return best;
  }

  /// Texto de la escala, p. ej. "20 m".
  static String scaleLabel(double meters) => '${meters.round()} m';

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.background);
    final area = Rect.fromLTRB(
      _pad,
      _pad,
      size.width - _pad,
      size.height - _pad - 24,
    );
    if (area.width <= 0 || area.height <= 0) return;
    final grid = Paint()
      ..color = palette.grid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(area, grid);
    if (points.isEmpty) {
      _text(
        canvas,
        emptyText,
        area.center,
        centered: true,
        color: palette.text,
      );
      return;
    }
    final extent = extentMeters(points);
    final pxPerMeter = math.min(area.width, area.height) / 2 / extent;
    final center = area.center;
    Offset toPx(TrailPoint p) =>
        Offset(center.dx + p.x * pxPerMeter, center.dy - p.y * pxPerMeter);

    final style = palette.styleFor(0);
    final line = Paint()
      ..color = style.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (points.length > 1) {
      final path = Path()..moveTo(toPx(points.first).dx, toPx(points.first).dy);
      for (final p in points.skip(1)) {
        final o = toPx(p);
        path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path, line);
    }
    // Inicio: cuadrado. Posición actual: círculo con borde (forma + color).
    final start = toPx(points.first);
    canvas.drawRect(
      Rect.fromCenter(center: start, width: 10, height: 10),
      Paint()..color = palette.axis,
    );
    final end = toPx(points.last);
    canvas
      ..drawCircle(end, 7, Paint()..color = style.color)
      ..drawCircle(
        end,
        7,
        Paint()
          ..color = palette.axis
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

    // Barra de escala en metros.
    final bar = scaleBarMeters(area.width * 0.4 / pxPerMeter);
    final barPx = bar * pxPerMeter;
    final y = size.height - 18;
    final x0 = area.left;
    final axis = Paint()
      ..color = palette.axis
      ..strokeWidth = 3;
    canvas
      ..drawLine(Offset(x0, y), Offset(x0 + barPx, y), axis)
      ..drawLine(Offset(x0, y - 5), Offset(x0, y + 5), axis)
      ..drawLine(Offset(x0 + barPx, y - 5), Offset(x0 + barPx, y + 5), axis);
    _text(
      canvas,
      scaleLabel(bar),
      Offset(x0 + barPx + 8, y),
      centered: false,
      color: palette.text,
    );
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at, {
    required bool centered,
    required Color color,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: kMinFontSize),
      ),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
    )..layout();
    final dx = centered ? at.dx - tp.width / 2 : at.dx;
    tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(TrailPainter old) =>
      old.version != version ||
      old.palette.background != palette.background ||
      old.textScaler != textScaler;
}
