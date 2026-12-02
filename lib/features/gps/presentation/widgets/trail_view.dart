import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/viz_palette.dart';
import 'package:hardware/features/gps/presentation/bloc/trail_cubit.dart';
import 'package:hardware/features/gps/presentation/widgets/trail_painter.dart';

/// Textos del rastro de GPS.
abstract final class TrailTexts {
  static const String title = 'Rastro relativo';
  static const String enable = 'Activar rastro';
  static const String disable = 'Desactivar rastro';
  static const String clear = 'Borrar rastro';
  static const String disabledInfo =
      'El rastro está desactivado. Actívalo para dibujar tu recorrido en '
      'metros, sin mapa.';
  static String summary(int count, double extentMeters) =>
      'Rastro: $count puntos, extensión de ${extentMeters.round()} metros';
}

/// Vista del rastro relativo: aviso de privacidad, escala en metros y botón
/// de borrar (Req. 9.5–9.8, 17.4, 17.5).
///
/// Recibe el estado ya convertido a metros; no conoce coordenadas absolutas.
class TrailView extends StatelessWidget {
  const TrailView({
    required this.state,
    required this.onEnable,
    required this.onDisable,
    required this.onClear,
    this.height = 220,
    super.key,
  });

  final TrailState state;
  final VoidCallback onEnable;
  final VoidCallback onDisable;
  final VoidCallback onClear;
  final double height;

  static const Size _minButton = Size(48, 48);

  String get _semanticLabel {
    if (!state.enabled || state.points.isEmpty) {
      return '${TrailTexts.title}: ${'Sin datos'}';
    }
    var extent = 0.0;
    for (final p in state.points) {
      extent = math.max(extent, math.max(p.x.abs(), p.y.abs()));
    }
    return TrailTexts.summary(state.points.length, extent);
  }

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: kMinFontSize);
    final palette = VizPalette.fromContext(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: const Text(
                TrailTexts.title,
                style: TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'El rastro se dibuja solo en la memoria de la aplicación, en metros '
              'desde tu primer punto. No se guarda ni se envía.',
              key: Key('trail_privacy_notice'),
              style: body,
            ),
            const SizedBox(height: 8),
            if (!state.enabled)
              const Text(
                TrailTexts.disabledInfo,
                key: Key('trail_disabled_info'),
                style: body,
              )
            else
              Semantics(
                label: _semanticLabel,
                image: true,
                excludeSemantics: true,
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: const Key('trail_canvas'),
                    size: Size(double.infinity, height),
                    painter: TrailPainter(
                      points: state.points,
                      version: state.version,
                      palette: palette,
                      emptyText: 'Sin datos',
                      textScaler: MediaQuery.textScalerOf(context),
                      textDirection: Directionality.of(context),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!state.enabled)
                  FilledButton(
                    key: const Key('trail_enable'),
                    style: FilledButton.styleFrom(minimumSize: _minButton),
                    onPressed: onEnable,
                    child: const Text(TrailTexts.enable, style: body),
                  )
                else
                  OutlinedButton(
                    key: const Key('trail_disable'),
                    style: OutlinedButton.styleFrom(minimumSize: _minButton),
                    onPressed: onDisable,
                    child: const Text(TrailTexts.disable, style: body),
                  ),
                OutlinedButton(
                  key: const Key('trail_clear'),
                  style: OutlinedButton.styleFrom(minimumSize: _minButton),
                  onPressed: state.points.isEmpty ? null : onClear,
                  child: const Text(TrailTexts.clear, style: body),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
