import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../domain/entities/accel_sample.dart';
import '../../../../domain/rules/sensor_display.dart';

/// Textos en español del indicador.
abstract final class IndicadorAcelerometroStrings {
  static const String waiting = 'Esperando datos del acelerómetro';
  static String announce(String x, String y, String z) =>
      'Acelerómetro: X $x, Y $y, Z $z';
}

/// Indicador visual del acelerómetro (Req. 4.3, 18.3).
///
/// Muestra un punto cuyo desplazamiento es proporcional a X/Y y limitado al
/// área.
///
/// La etiqueta semántica se actualiza como máximo una vez por segundo
/// ([announceInterval]) para no saturar a los lectores de pantalla.
class IndicadorAcelerometro extends StatefulWidget {
  const IndicadorAcelerometro({
    required this.sample,
    this.range = 10,
    this.size = 240,
    this.announceInterval = const Duration(seconds: 1),
    super.key,
  });

  final AccelSample? sample;

  /// Valor de eje que corresponde al borde del área.
  final double range;
  final double size;
  final Duration announceInterval;

  @override
  State<IndicadorAcelerometro> createState() => _IndicadorAcelerometroState();
}

class _IndicadorAcelerometroState extends State<IndicadorAcelerometro> {
  static const double _dotRadius = 16;

  String _label = IndicadorAcelerometroStrings.waiting;
  DateTime? _lastAnnounce;
  Timer? _pending;

  @override
  void initState() {
    super.initState();
    _label = _labelFor(widget.sample);
    if (widget.sample != null) _lastAnnounce = DateTime.now();
  }

  @override
  void didUpdateWidget(IndicadorAcelerometro oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sample != widget.sample) _scheduleAnnounce();
  }

  @override
  void dispose() {
    _pending?.cancel();
    super.dispose();
  }

  String _labelFor(AccelSample? s) => s == null
      ? IndicadorAcelerometroStrings.waiting
      : IndicadorAcelerometroStrings.announce(
          formatAxis(s.x),
          formatAxis(s.y),
          formatAxis(s.z),
        );

  void _scheduleAnnounce() {
    if (_pending != null) return; // ya hay una actualización programada
    final last = _lastAnnounce;
    final now = DateTime.now();
    final elapsed = last == null
        ? widget.announceInterval
        : now.difference(last);
    if (elapsed >= widget.announceInterval) {
      _applyLabel();
    } else {
      _pending = Timer(widget.announceInterval - elapsed, () {
        _pending = null;
        if (mounted) _applyLabel();
      });
    }
  }

  void _applyLabel() {
    setState(() {
      _label = _labelFor(widget.sample);
      _lastAnnounce = DateTime.now();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = widget.sample;
    final radius = widget.size / 2 - _dotRadius;
    final off = s == null
        ? const IndicatorOffset(0, 0)
        : indicatorOffset(s.x, s.y, widget.range, radius);

    final area = SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.primary, width: 2),
                color: scheme.surface,
              ),
            ),
          ),
          Center(
            child: Container(
              width: 2,
              height: widget.size,
              color: scheme.outline,
            ),
          ),
          Center(
            child: Container(
              height: 2,
              width: widget.size,
              color: scheme.outline,
            ),
          ),
          Positioned(
            left: widget.size / 2 + off.dx - _dotRadius,
            top: widget.size / 2 + off.dy - _dotRadius,
            child: Container(
              width: _dotRadius * 2,
              height: _dotRadius * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary,
                border: Border.all(color: scheme.onSurface, width: 2),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      liveRegion: true,
      label: _label,
      excludeSemantics: true,
      child: area,
    );
  }
}
