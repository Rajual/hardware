import 'package:flutter/material.dart';
import 'package:hardware/core/theme/app_theme.dart';
import 'package:hardware/presentation/learning/content/code_insights.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';

/// Bloque "Cómo lo hace el código": fragmento real, archivo de origen y
/// acceso a la teoría (Req. 6.1–6.4).
class CodeInsightCard extends StatelessWidget {
  const CodeInsightCard({required this.insight, this.onOpenTheory, super.key});

  final CodeInsight insight;

  /// Abre el tema teórico relacionado. Si es `null` no se muestra el botón.
  final VoidCallback? onOpenTheory;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: const Text(
                LearningTexts.howCodeDoesItTitle,
                style: TextStyle(
                  fontSize: kMinFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              insight.sourcePath,
              key: const Key('code_insight_source'),
              style: const TextStyle(
                fontSize: kMinFontSize,
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 8),
            Semantics(
              container: true,
              label: insight.summaryLabel,
              child: SingleChildScrollView(
                key: const Key('code_insight_scroll'),
                scrollDirection: Axis.horizontal,
                child: SelectableText(
                  insight.snippet.trim(),
                  key: const Key('code_insight_snippet'),
                  style: const TextStyle(
                    fontSize: kMinFontSize,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ),
            if (onOpenTheory != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('code_insight_theory'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: onOpenTheory,
                  child: const Text(
                    LearningTexts.viewTheory,
                    style: TextStyle(fontSize: kMinFontSize),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
