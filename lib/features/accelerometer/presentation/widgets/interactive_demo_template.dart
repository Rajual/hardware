import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/components/demo_scaffold.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

/// Plantilla de demo interactiva (Req. 13.1-13.5, 15.7, Stitch TPL-02).
///
/// Organiza las secciones opcionales en este orden: estado de suscripción
/// (indicador del [DemoScaffold]), visualización viva, panel explicativo,
/// reto guiado, selector de frecuencia, bloque de código y tarjeta de
/// curiosidades, con ritmo espacial de 16 dp (`DsSpacing.lg`).
class InteractiveDemoTemplate extends StatelessWidget {
  const InteractiveDemoTemplate({
    required this.title,
    this.subscriptionActive,
    this.visualization,
    this.explanation,
    this.challenge,
    this.frequencySelector,
    this.codeInsight,
    this.curiosities,
    this.onOpenTheory,
    this.onBack,
    this.onDispose,
    this.lifecycle,
    this.actions = const [],
    this.bodyWrapper,
    super.key,
  });

  final String title;
  final bool? subscriptionActive;
  final Widget? visualization;
  final Widget? explanation;
  final Widget? challenge;
  final Widget? frequencySelector;
  final Widget? codeInsight;
  final Widget? curiosities;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final FutureOr<void> Function()? onDispose;
  final DemoLifecycleBinding? lifecycle;
  final List<Widget> actions;
  final Widget Function(BuildContext context, Widget content)? bodyWrapper;

  List<Widget> get _sections => [
    ?visualization,
    ?explanation,
    ?challenge,
    ?frequencySelector,
    ?codeInsight,
    ?curiosities,
  ];

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: title,
      subscriptionActive: subscriptionActive,
      onOpenTheory: onOpenTheory,
      onBack: onBack,
      onDispose: onDispose,
      lifecycle: lifecycle,
      actions: actions,
      body: Builder(
        builder: (context) {
          final content = _content();
          final wrap = bodyWrapper;
          return wrap == null ? content : wrap(context, content);
        },
      ),
    );
  }

  Widget _content() {
    final sections = _sections;
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: DsSpacing.pagePadding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: 0,
                maxWidth: constraints.maxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < sections.length; i++) ...[
                    if (i > 0) const SizedBox(height: DsSpacing.lg),
                    sections[i],
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
