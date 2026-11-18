import 'package:flutter/material.dart';
import 'package:hardware/core/rate/ui_rate_limiter.dart';
import 'package:hardware/core/theme/app_theme.dart';
import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/domain/entities/learning/interpretation.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';

/// Panel "¿Qué estoy viendo?" (Req. 5.1, 5.2, 5.4–5.7).
///
/// Muestra la interpretación de la última muestra, la unidad y el rango
/// normal. Sin datos muestra el texto de espera. El anuncio para lectores de
/// pantalla se emite como máximo una vez por segundo.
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
  String _announced = LearningTexts.waitingForData;

  Interpretation get _current =>
      widget.interpretation ??
      const Interpretation(key: InterpretationKey.waiting);

  String _text(Interpretation i) =>
      LearningTexts.interpretation(i.key, values: i.values);

  String _full(Interpretation i) {
    final base = _text(i);
    if (!i.unusual) return base;
    final cause = LearningTexts.unusualCause(i.key);
    return '${LearningTexts.unusualValue}: $base $cause'.trim();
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
    const body = TextStyle(fontSize: kMinFontSize);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: const Text(
                LearningTexts.whatAmISeeingTitle,
                style: TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              container: true,
              label: _announced,
              child: ExcludeSemantics(
                child: Text(
                  waiting ? LearningTexts.waitingForData : _text(i),
                  key: const Key('explanation_text'),
                  style: body,
                ),
              ),
            ),
            if (i.unusual && !waiting) ...[
              const SizedBox(height: 8),
              Row(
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
                      '${LearningTexts.unusualValue}. '
                      '${LearningTexts.unusualCause(i.key)}',
                      key: const Key('explanation_unusual'),
                      style: body.copyWith(color: scheme.error),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Unidad: ${LearningTexts.unitName(widget.component)}',
              key: const Key('explanation_unit'),
              style: body,
            ),
            Text(
              LearningTexts.rangeNote(widget.component),
              key: const Key('explanation_range'),
              style: body,
            ),
          ],
        ),
      ),
    );
  }
}
