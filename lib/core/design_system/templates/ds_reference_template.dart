import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';

/// Template T4: Plantilla para páginas editoriales, de referencia técnica o
/// diagnóstico del dispositivo con soporte de tecla Escape y almacenamiento
/// de desplazamiento.
class DsReferenceTemplate extends StatelessWidget {
  const DsReferenceTemplate({
    required this.title,
    required this.children,
    this.storageKey,
    this.actions = const [],
    super.key,
  });

  final String title;
  final List<Widget> children;
  final Key? storageKey;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            unawaited(Navigator.of(context).maybePop()),
      },
      child: Focus(
        autofocus: true,
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                title,
                style: const TextStyle(fontSize: kMinFontSize),
              ),
              actions: actions,
            ),
            body: SingleChildScrollView(
              key: storageKey,
              padding: DsSpacing.pagePadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
