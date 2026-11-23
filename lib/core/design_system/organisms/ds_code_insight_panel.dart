import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/atoms/ds_action_button.dart';
import 'package:hardware/core/design_system/molecules/ds_code_block.dart';
import 'package:hardware/core/design_system/organisms/ds_section_card.dart';

/// Organismo O5: Tarjeta de inspección de código fuente real con acceso
/// opcional a la teoría relacionada.
class DsCodeInsightPanel extends StatelessWidget {
  const DsCodeInsightPanel({
    required this.title,
    required this.code,
    this.sourcePath,
    this.semanticsLabel,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.sourceKey,
    this.scrollKey,
    this.codeKey,
    super.key,
  });

  final String title;
  final String code;
  final String? sourcePath;
  final String? semanticsLabel;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final Key? sourceKey;
  final Key? scrollKey;
  final Key? codeKey;

  @override
  Widget build(BuildContext context) {
    return DsSectionCard(
      title: title,
      footer: onAction != null && actionLabel != null
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: DsActionButton(
                key: actionKey,
                label: actionLabel!,
                variant: DsButtonVariant.ghost,
                onPressed: onAction,
              ),
            )
          : null,
      child: DsCodeBlock(
        code: code,
        sourcePath: sourcePath,
        semanticsLabel: semanticsLabel,
        sourceKey: sourceKey,
        scrollKey: scrollKey,
        codeKey: codeKey,
      ),
    );
  }
}
