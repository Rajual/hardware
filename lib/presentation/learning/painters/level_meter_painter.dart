import 'package:flutter/material.dart';
import 'package:hardware/presentation/learning/theme/viz_palette.dart';

/// Dibuja una barra horizontal de nivel con marcas de umbral (Req. 9.4).
///
/// [fraction] está en [0, 1] y `null` indica que no hay datos. [markers] son
/// fracciones (en [0, 1]) donde se dibuja una marca de categoría. El relleno
/// usa un patrón de rayas además del color para no depender solo del color
/// (Req. 15.5). Repinta solo cuando cambia alguno de sus datos.
class LevelMeterPainter extends CustomPainter {
  LevelMeterPainter({
    required this.fraction,
    required this.palette,
    this.markers = const [],
    this.stripe = false,
  });

  final double? fraction;
  final VizPalette palette;
  final List<double> markers;

  /// Si es verdadero, el relleno lleva rayas diagonales.
  final bool stripe;

  @override
  void paint(Canvas canvas, Size size) {
    final track = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(
      track,
      Radius.circular(size.height / 2),
    );
    canvas.drawRRect(rrect, Paint()..color = palette.background);
    canvas.save();
    canvas.clipRRect(rrect);

    final f = fraction;
    if (f != null && f.isFinite) {
      final width = size.width * f.clamp(0.0, 1.0);
      final fill = Rect.fromLTWH(0, 0, width, size.height);
      canvas.drawRect(fill, Paint()..color = palette.styleFor(0).color);
      if (stripe && width > 0) {
        final line = Paint()
          ..color = palette.background
          ..strokeWidth = 2;
        canvas.save();
        canvas.clipRect(fill);
        for (var x = -size.height; x < width; x += 10) {
          canvas.drawLine(
            Offset(x, size.height),
            Offset(x + size.height, 0),
            line,
          );
        }
        canvas.restore();
      }
    }

    final tick = Paint()
      ..color = palette.axis
      ..strokeWidth = 2;
    for (final m in markers) {
      if (!m.isFinite) continue;
      final x = size.width * m.clamp(0.0, 1.0);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), tick);
    }
    canvas.restore();

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = palette.axis
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(LevelMeterPainter old) =>
      old.fraction != fraction ||
      old.stripe != stripe ||
      old.palette.background != palette.background ||
      old.palette.axis != palette.axis ||
      old.markers.length != markers.length ||
      !_sameMarkers(old.markers);

  bool _sameMarkers(List<double> other) {
    for (var i = 0; i < markers.length; i++) {
      if (markers[i] != other[i]) return false;
    }
    return true;
  }
}
