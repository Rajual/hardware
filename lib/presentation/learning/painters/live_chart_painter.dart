import 'package:flutter/material.dart';
import 'package:hardware/core/theme/app_theme.dart';
import 'package:hardware/domain/entities/learning/sample_window.dart';
import 'package:hardware/domain/rules/learning/chart_mapping.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';
import 'package:hardware/presentation/learning/theme/viz_palette.dart';

/// Dibuja las series de una [SampleWindow] de vectores (un valor por serie).
///
/// El eje X cubre los últimos [SampleWindow.span] hasta la última muestra y
/// el eje Y el rango [minY, maxY]. No usa animaciones: dibuja el último
/// estado. Repinta solo cuando cambia [SampleWindow.version] (Req. 14.8).
class LiveChartPainter extends CustomPainter {
  LiveChartPainter({
    required this.window,
    required this.seriesCount,
    required this.minY,
    required this.maxY,
    required this.palette,
    this.textScaler = TextScaler.noScaling,
    this.textDirection = TextDirection.ltr,
  });

  final SampleWindow<List<double>> window;
  final int seriesCount;
  final double minY;
  final double maxY;
  final VizPalette palette;
  final TextScaler textScaler;
  final TextDirection textDirection;

  static const double _padLeft = 56;
  static const double _padRight = 8;
  static const double _padVertical = 12;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.background);
    final plot = Rect.fromLTRB(
      _padLeft,
      _padVertical,
      size.width - _padRight,
      size.height - _padVertical,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    _drawGrid(canvas, plot);

    if (window.isEmpty) {
      _drawText(
        canvas,
        LearningTexts.noData,
        plot.center,
        centered: true,
        maxWidth: plot.width,
      );
      return;
    }

    final items = window.items;
    final last = items.last.at;
    final spanMicros = SampleWindow.span.inMicroseconds;
    canvas.save();
    canvas.clipRect(plot.inflate(1));
    for (var s = 0; s < seriesCount; s++) {
      final style = palette.styleFor(s);
      final path = Path();
      var started = false;
      for (final item in items) {
        if (s >= item.value.length) continue;
        final v = item.value[s];
        if (!v.isFinite) {
          started = false;
          continue;
        }
        final age = last.difference(item.at).inMicroseconds;
        final fx = 1 - (age / spanMicros).clamp(0.0, 1.0);
        final fy = valueToFraction(v, minY, maxY);
        final p = Offset(
          plot.left + fx * plot.width,
          plot.bottom - fy * plot.height,
        );
        if (started) {
          path.lineTo(p.dx, p.dy);
        } else {
          path.moveTo(p.dx, p.dy);
          started = true;
        }
      }
      _strokePath(canvas, path, style);
    }
    canvas.restore();
  }

  void _drawGrid(Canvas canvas, Rect plot) {
    final grid = Paint()
      ..color = palette.grid
      ..strokeWidth = 1;
    final axis = Paint()
      ..color = palette.axis
      ..strokeWidth = 1.5;
    for (var i = 0; i <= 2; i++) {
      final y = plot.bottom - plot.height * i / 2;
      canvas.drawLine(
        Offset(plot.left, y),
        Offset(plot.right, y),
        i == 0 ? axis : grid,
      );
    }
    canvas.drawLine(plot.topLeft, plot.bottomLeft, axis);
    _drawText(
      canvas,
      _fmt(maxY),
      Offset(plot.left - 4, plot.top),
      alignRight: true,
      maxWidth: _padLeft - 4,
    );
    _drawText(
      canvas,
      _fmt(minY),
      Offset(plot.left - 4, plot.bottom),
      alignRight: true,
      maxWidth: _padLeft - 4,
    );
  }

  void _strokePath(Canvas canvas, Path path, SeriesStyle style) {
    final paint = Paint()
      ..color = style.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = style.pattern == StrokePattern.dotted
          ? StrokeCap.round
          : StrokeCap.butt;
    switch (style.pattern) {
      case StrokePattern.solid:
        canvas.drawPath(path, paint);
      case StrokePattern.dashed:
        _drawDashed(canvas, path, paint, on: 10, off: 6);
      case StrokePattern.dotted:
        _drawDashed(canvas, path, paint, on: 0.1, off: 6);
    }
  }

  void _drawDashed(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double on,
    required double off,
  }) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = (d + on).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d += on + off;
      }
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset anchor, {
    required double maxWidth,
    bool centered = false,
    bool alignRight = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: palette.text, fontSize: kMinFontSize),
      ),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    var dx = anchor.dx;
    final dy = anchor.dy - tp.height / 2;
    if (centered) dx -= tp.width / 2;
    if (alignRight) dx -= tp.width;
    tp.paint(canvas, Offset(dx, dy));
    tp.dispose();
  }

  static String _fmt(double v) {
    if (!v.isFinite) return '0';
    return v.abs() >= 100 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  @override
  bool shouldRepaint(LiveChartPainter old) =>
      old.window.version != window.version ||
      old.minY != minY ||
      old.maxY != maxY ||
      old.seriesCount != seriesCount ||
      old.palette.background != palette.background ||
      old.palette.series.first.color != palette.series.first.color ||
      old.textScaler != textScaler;
}
