import 'package:flutter/material.dart';
import 'package:hardware/core/rate/ui_rate_limiter.dart';
import 'package:hardware/domain/entities/learning/sample_window.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';
import 'package:hardware/presentation/learning/painters/live_chart_painter.dart';
import 'package:hardware/presentation/learning/theme/viz_palette.dart';
import 'package:hardware/presentation/learning/widgets/legend.dart';

/// Gráfica viva de los últimos 10 s: `RepaintBoundary` + `CustomPaint` +
/// leyenda + `Semantics` (Req. 8.1, 8.10, 8.11, 14.8).
///
/// [window] contiene un vector por muestra con un valor por serie, en el
/// mismo orden que [seriesLabels]. El resumen semántico se actualiza como
/// máximo una vez por segundo. La gráfica no usa animaciones, por lo que
/// respeta `MediaQuery.disableAnimations` (solo dibuja el último estado).
class LiveChart extends StatefulWidget {
  const LiveChart({
    required this.window,
    required this.seriesLabels,
    required this.minY,
    required this.maxY,
    required this.title,
    this.unit = '',
    this.height = 200,
    super.key,
  });

  final SampleWindow<List<double>> window;
  final List<String> seriesLabels;
  final double minY;
  final double maxY;

  /// Nombre de la gráfica para lectores de pantalla.
  final String title;

  /// Unidad abreviada para el resumen semántico.
  final String unit;
  final double height;

  @override
  State<LiveChart> createState() => _LiveChartState();
}

class _LiveChartState extends State<LiveChart> {
  final UiRateLimiter<String> _limiter = UiRateLimiter<String>(maxPerSecond: 1);
  String _label = '';

  String _summary() {
    final w = widget.window;
    if (w.isEmpty) return '${widget.title}: ${LearningTexts.noData}';
    final last = w.items.last.value;
    final parts = <String>[];
    for (var i = 0; i < widget.seriesLabels.length && i < last.length; i++) {
      final v = last[i];
      final text = v.isFinite ? v.toStringAsFixed(1) : '0';
      parts.add('${widget.seriesLabels[i]} $text ${widget.unit}'.trim());
    }
    return '${widget.title}: ${parts.join(', ')}';
  }

  void _refreshLabel() {
    final next = _summary();
    if (_label.isEmpty) {
      _limiter.accept([Timestamped(next, DateTime.now())]);
      _label = next;
      return;
    }
    if (next == _label) return;
    final out = _limiter.accept([Timestamped(next, DateTime.now())]);
    if (out.isNotEmpty) _label = next;
  }

  @override
  Widget build(BuildContext context) {
    _refreshLabel();
    final palette = VizPalette.fromContext(context);
    final scaler = MediaQuery.textScalerOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: _label,
          liveRegion: false,
          image: true,
          excludeSemantics: true,
          child: RepaintBoundary(
            child: CustomPaint(
              size: Size(double.infinity, widget.height),
              painter: LiveChartPainter(
                window: widget.window,
                seriesCount: widget.seriesLabels.length,
                minY: widget.minY,
                maxY: widget.maxY,
                palette: palette,
                textScaler: scaler,
                textDirection: Directionality.of(context),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Legend(labels: widget.seriesLabels, palette: palette),
      ],
    );
  }
}
