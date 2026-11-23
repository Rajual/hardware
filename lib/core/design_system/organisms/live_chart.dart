import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/atoms/ds_badge.dart';
import 'package:hardware/core/design_system/atoms/ds_eyebrow.dart';
import 'package:hardware/core/design_system/molecules/series_legend.dart';
import 'package:hardware/core/design_system/organisms/live_chart_painter.dart';
import 'package:hardware/core/design_system/theme/viz_palette.dart';
import 'package:hardware/core/design_system/tokens/ds_colors.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/learning/learning_texts.dart';
import 'package:hardware/core/learning/sample_window.dart';
import 'package:hardware/core/sensor_stream/ui_rate_limiter.dart';

/// Gráfica viva de los últimos 10 s (Stitch ORG-08): monitor de señal con
/// cabecera técnica, lienzo `RepaintBoundary` + `CustomPaint` con borde hairline
/// y barra inferior de leyenda + `Semantics` (Req. 8.1, 8.10, 8.11, 14.8).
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
    final ds = DsSemanticColors.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    return Container(
      padding: DsSpacing.cardPadding,
      decoration: BoxDecoration(
        color: ds.highContrast ? ds.neutralBg : Colors.white,
        borderRadius: DsRadius.lgAll,
        border: Border.all(
          color: ds.subtleBorder,
          width: ds.highContrast ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DsEyebrow(
                  text: widget.title,
                  showDot: true,
                  dotColor: ds.successFg,
                ),
              ),
              if (widget.unit.isNotEmpty)
                DsBadge(label: widget.unit, tone: DsTone.info),
            ],
          ),
          const SizedBox(height: DsSpacing.sm),
          Container(
            decoration: BoxDecoration(
              borderRadius: DsRadius.smAll,
              border: Border.all(color: ds.subtleBorder),
            ),
            child: ClipRRect(
              borderRadius: DsRadius.smAll,
              child: Semantics(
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
            ),
          ),
          const SizedBox(height: DsSpacing.sm + 2),
          Divider(
            height: 1,
            thickness: 1,
            color: ds.subtleBorder.withValues(alpha: 0.75),
          ),
          const SizedBox(height: DsSpacing.sm),
          Legend(labels: widget.seriesLabels, palette: palette),
        ],
      ),
    );
  }
}
