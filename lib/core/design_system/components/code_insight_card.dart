import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/ds_action_button.dart';
import 'package:hardware/core/design_system/components/ds_code_block.dart';
import 'package:hardware/core/design_system/components/ds_section_card.dart';
import 'package:hardware/core/foundation/theory_topic.dart';
import 'package:hardware/core/sensor/learning_texts.dart';

/// Bloque "Cómo lo hace el código": fragmento real, archivo de origen y
/// acceso opcional a la teoría relacionada (Req. 6.1–6.4).
class CodeInsightCard extends StatelessWidget {
  const CodeInsightCard({required this.insight, this.onOpenTheory, super.key});

  final CodeInsight insight;
  final VoidCallback? onOpenTheory;

  @override
  Widget build(BuildContext context) {
    return DsSectionCard(
      title: LearningTexts.howCodeDoesItTitle,
      footer: onOpenTheory != null
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: DsActionButton(
                key: const Key('code_insight_theory'),
                label: LearningTexts.viewTheory,
                variant: DsButtonVariant.ghost,
                onPressed: onOpenTheory,
              ),
            )
          : null,
      child: DsCodeBlock(
        code: insight.snippet,
        sourcePath: insight.sourcePath,
        semanticsLabel: insight.summaryLabel,
        sourceKey: const Key('code_insight_source'),
        scrollKey: const Key('code_insight_scroll'),
        codeKey: const Key('code_insight_snippet'),
      ),
    );
  }
}
