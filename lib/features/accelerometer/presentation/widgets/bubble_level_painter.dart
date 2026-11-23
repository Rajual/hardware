import 'package:flutter/material.dart';

/// Dibuja un nivel de burbuja: círculo, retícula y burbuja desplazada.
///
/// [dx] y [dy] son fracciones en [-1, 1] del radio útil (ver
/// `bubbleRadiusFraction`). Repinta solo si cambia la posición, el color o
/// la presencia de dato (Req. 14.8).
class BubbleLevelPainter extends CustomPainter {
  const BubbleLevelPainter({
    required this.dx,
    required this.dy,
    required this.hasData,
    required this.ringColor,
    required this.gridColor,
    required this.bubbleColor,
    required this.bubbleBorderColor,
    this.bubbleRadius = 16,
  });

  final double dx;
  final double dy;
  final bool hasData;
  final Color ringColor;
  final Color gridColor;
  final Color bubbleColor;
  final Color bubbleBorderColor;
  final double bubbleRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2;
    if (outer <= 0) return;
    canvas.drawCircle(
      center,
      outer - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ringColor,
    );
    final grid = Paint()
      ..strokeWidth = 1.5
      ..color = gridColor;
    canvas
      ..drawLine(
        Offset(center.dx - outer, center.dy),
        Offset(center.dx + outer, center.dy),
        grid,
      )
      ..drawLine(
        Offset(center.dx, center.dy - outer),
        Offset(center.dx, center.dy + outer),
        grid,
      )
      ..drawCircle(
        center,
        bubbleRadius + 4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = gridColor,
      );
    if (!hasData) return;
    final reach = (outer - bubbleRadius - 2).clamp(0.0, double.infinity);
    final pos = center + Offset(dx * reach, dy * reach);
    canvas
      ..drawCircle(pos, bubbleRadius, Paint()..color = bubbleColor)
      ..drawCircle(
        pos,
        bubbleRadius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = bubbleBorderColor,
      );
  }

  @override
  bool shouldRepaint(BubbleLevelPainter old) =>
      old.dx != dx ||
      old.dy != dy ||
      old.hasData != hasData ||
      old.ringColor != ringColor ||
      old.gridColor != gridColor ||
      old.bubbleColor != bubbleColor ||
      old.bubbleBorderColor != bubbleBorderColor ||
      old.bubbleRadius != bubbleRadius;
}
