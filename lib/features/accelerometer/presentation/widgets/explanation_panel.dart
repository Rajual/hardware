import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_badge.dart';
import 'package:hardware/core/design_system/components/ds_icon_box.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/sensor/ui_rate_limiter.dart';

import '../../domain/accelerometer_interpretation.dart';

/// Panel "¿Qué estoy viendo?" (Req. 5.1, 5.2, 5.4–5.7, Stitch ORG-09).
///
/// Muestra la interpretación de la última muestra en una caja de síntesis,
/// alerta de anomalía con borde lateral y píldoras técnicas de unidad y rango.
class ExplanationPanel extends StatefulWidget {
  const ExplanationPanel({
    required this.component,
    this.interpretation,
    this.clock = DateTime.now,
    super.key,
  });

  final ComponentId component;

  /// Interpretación vigente; `null` mientras no llegan datos.
  final Interpretation? interpretation;

  /// Reloj inyectable para el limitador del anuncio.
  final DateTime Function() clock;

  @override
  State<ExplanationPanel> createState() => _ExplanationPanelState();
}

class _ExplanationPanelState extends State<ExplanationPanel> {
  final UiRateLimiter<String> _announceLimiter = UiRateLimiter<String>(
    maxPerSecond: 1,
  );
  String _announced = 'Esperando datos del sensor';

  Interpretation get _current =>
      widget.interpretation ??
      const Interpretation(key: InterpretationKey.waiting);

  String _text(Interpretation i) =>
      _interpretText(i.key, i.values);

  String _full(Interpretation i) {
    final base = _text(i);
    if (!i.unusual) return base;
    const cause = 'Puede deberse a un golpe, una sacudida fuerte o una caída.';
    return '${'Valor inusual'}: $base $cause'.trim();
  }

  @override
  void initState() {
    super.initState();
    _announce();
  }

  @override
  void didUpdateWidget(ExplanationPanel old) {
    super.didUpdateWidget(old);
    if (old.interpretation != widget.interpretation) _announce();
  }

  void _announce() {
    final text = _full(_current);
    final accepted = _announceLimiter.accept([
      Timestamped<String>(text, widget.clock()),
    ]);
    if (accepted.isNotEmpty) _announced = accepted.last.value;
  }

  @override
  Widget build(BuildContext context) {
    final i = _current;
    final waiting = i.key == InterpretationKey.waiting;
    final scheme = Theme.of(context).colorScheme;
    final ds = DsSemanticColors.of(context);
    const body = TextStyle(fontSize: kMinFontSize);

    Widget metaChip(String text, Key key) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DsSpacing.md,
          vertical: DsSpacing.xs + 2,
        ),
        decoration: BoxDecoration(
          color: ds.neutralBg,
          borderRadius: DsRadius.pillAll,
          border: Border.all(color: ds.subtleBorder),
        ),
        child: Text(
          text,
          key: key,
          style: TextStyle(
            fontSize: kMinFontSize,
            fontFamily: 'monospace',
            color: ds.neutralFg,
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: DsSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: DsSpacing.sm,
              runSpacing: DsSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const DsIconBox(
                  icon: Icons.psychology_outlined,
                  tone: DsTone.info,
                  size: 36,
                  iconSize: 20,
                ),
                Semantics(
                  header: true,
                  child: const Text(
                    '¿Qué estoy viendo?',
                    style: TextStyle(
                      fontSize: kMinFontSize,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                DsBadge(
                  label: waiting ? 'En espera' : 'Sincronizado',
                  tone: waiting ? DsTone.neutral : DsTone.success,
                  showDot: true,
                ),
              ],
            ),
            const SizedBox(height: DsSpacing.sm + 2),
            Divider(
              height: 1,
              thickness: 1,
              color: ds.subtleBorder.withValues(alpha: 0.75),
            ),
            const SizedBox(height: DsSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(DsSpacing.md),
              decoration: BoxDecoration(
                color: ds.highContrast ? ds.neutralBg : const Color(0xFFF8FAFC),
                borderRadius: DsRadius.mdAll,
                border: Border.all(color: ds.subtleBorder),
              ),
              child: Semantics(
                liveRegion: true,
                container: true,
                label: _announced,
                child: ExcludeSemantics(
                  child: Text(
                    waiting ? 'Esperando datos del sensor' : _text(i),
                    key: const Key('explanation_text'),
                    style: body,
                  ),
                ),
              ),
            ),
            if (i.unusual && !waiting) ...[
              const SizedBox(height: DsSpacing.sm + 2),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(DsSpacing.md),
                decoration: BoxDecoration(
                  color: ds.dangerBg,
                  borderRadius: DsRadius.mdAll,
                  border: Border.all(color: ds.dangerBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: kMinFontSize + 4,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${'Valor inusual'}. '
                        '${'Puede deberse a un golpe, una sacudida fuerte o una caída.'}',
                        key: const Key('explanation_unusual'),
                        style: body.copyWith(color: scheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: DsSpacing.md),
            Wrap(
              spacing: DsSpacing.sm,
              runSpacing: DsSpacing.sm,
              children: [
                metaChip(
                  'Unidad: ${'metros por segundo al cuadrado (m/s²)'}',
                  const Key('explanation_unit'),
                ),
                metaChip(
                  'En reposo, la suma de los tres ejes ronda 9.8 m/s², la gravedad terrestre.',
                  const Key('explanation_range'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _interpretText(InterpretationKey key, List<double> values) {
  final v = values.isEmpty ? 0.0 : values.first;
  String n(double val, [int d = 1]) =>
      val.isFinite ? val.toStringAsFixed(d) : '0';
  return switch (key) {
    InterpretationKey.accelFlat =>
      '${n(v)} m/s² en Z: el teléfono está plano.',
    InterpretationKey.accelTilted =>
      'El teléfono está inclinado ${n(v, 0)}° respecto de la posición plana.',
    InterpretationKey.accelFreeFall =>
      'La fuerza medida es de solo ${n(v)} m/s²: el teléfono está en caída libre o casi.',
    InterpretationKey.accelUnusual =>
      'La fuerza medida es de ${n(v)} m/s², un valor poco común.',
    InterpretationKey.waiting => 'Esperando datos del sensor',
  };
}
