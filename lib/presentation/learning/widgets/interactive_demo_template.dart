import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hardware/presentation/widgets/demo_lifecycle.dart';
import 'package:hardware/presentation/widgets/demo_scaffold.dart';

/// Plantilla de demo interactiva (Req. 13.1-13.5, 15.7).
///
/// Organiza las secciones opcionales en este orden: estado de suscripción
/// (indicador del [DemoScaffold]), visualización viva, panel explicativo,
/// reto guiado, selector de frecuencia, bloque de código y tarjeta de
/// curiosidades. Las secciones no proporcionadas se omiten.
///
/// Todo el contenido va dentro de [DemoScaffold], por lo que conserva el
/// acceso a la teoría, la tecla Escape y la integración con el ciclo de vida.
/// Usa un único desplazamiento vertical y no desborda hasta 320 dp con
/// factor de escala de texto 2.0.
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

  /// Estado de la suscripción; `null` oculta el indicador.
  final bool? subscriptionActive;

  /// Visualización viva.
  final Widget? visualization;

  /// Panel explicativo.
  final Widget? explanation;

  /// Reto guiado.
  final Widget? challenge;

  /// Selector de frecuencia.
  final Widget? frequencySelector;

  /// Bloque de código.
  final Widget? codeInsight;

  /// Tarjeta de curiosidades.
  final Widget? curiosities;

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final FutureOr<void> Function()? onDispose;
  final DemoLifecycleBinding? lifecycle;
  final List<Widget> actions;

  /// Envuelve el área desplazable (por ejemplo con un flujo de permisos o
  /// proveedores de estado). El contenido queda dentro de [DemoScaffold].
  final Widget Function(BuildContext context, Widget content)? bodyWrapper;

  /// Secciones presentes, en el orden definido por el Req. 13.1.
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
            padding: const EdgeInsets.all(12),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: 0,
                maxWidth: constraints.maxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < sections.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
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
