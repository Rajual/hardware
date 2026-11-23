import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/learning/code_insights.dart';
import 'package:hardware/core/learning/learning_texts.dart';

/// Bloque "Cómo lo hace el código": fragmento real, archivo de origen y
/// acceso a la teoría (Req. 6.1–6.4).
class CodeInsightCard extends StatelessWidget {
  const CodeInsightCard({required this.insight, this.onOpenTheory, super.key});

  final CodeInsight insight;

  /// Abre el tema teórico relacionado. Si es `null` no se muestra el botón.
  final VoidCallback? onOpenTheory;

  @override
  Widget build(BuildContext context) {
    return DsCodeInsightPanel(
      title: LearningTexts.howCodeDoesItTitle,
      sourcePath: insight.sourcePath,
      code: insight.snippet,
      semanticsLabel: insight.summaryLabel,
      sourceKey: const Key('code_insight_source'),
      scrollKey: const Key('code_insight_scroll'),
      codeKey: const Key('code_insight_snippet'),
      actionLabel: onOpenTheory != null ? LearningTexts.viewTheory : null,
      actionKey: const Key('code_insight_theory'),
      onAction: onOpenTheory,
    );
  }
}
