import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/viz_palette.dart';
import 'package:hardware/core/learning/learning_texts.dart';
import 'package:hardware/features/light_sensor/presentation/widgets/level_meter_painter.dart';

/// Medidor de nivel: barra con la categoría y el valor en texto (Req. 9.4,
/// 9.12).
///
/// Sin datos ([fraction] nulo) muestra "Sin datos". La categoría y el valor
/// se muestran siempre como texto, de modo que no dependen del color.
class LevelMeter extends StatelessWidget {
  const LevelMeter({
    required this.title,
    required this.fraction,
    required this.valueText,
    required this.categoryText,
    this.markers = const [],
    this.stripe = false,
    this.height = 24,
    super.key,
  });

  /// Nombre del medidor para lectores de pantalla.
  final String title;

  /// Nivel normalizado en [0, 1]; `null` si no hay datos.
  final double? fraction;

  /// Valor con unidad, por ejemplo "120 lx". Se ignora si no hay datos.
  final String valueText;

  /// Categoría en texto, por ejemplo "Interior". Se ignora si no hay datos.
  final String categoryText;

  final List<double> markers;
  final bool stripe;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hasData = fraction != null;
    final summary = hasData
        ? '$title: $valueText, $categoryText'
        : '$title: ${LearningTexts.noData}';
    final palette = VizPalette.fromContext(context);
    return Semantics(
      container: true,
      label: summary,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              key: const Key('level_meter_bar'),
              size: Size(double.infinity, height),
              painter: LevelMeterPainter(
                fraction: fraction,
                palette: palette,
                markers: markers,
                stripe: stripe,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasData ? '$valueText · $categoryText' : LearningTexts.noData,
            key: const Key('level_meter_text'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: kMinFontSize,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
