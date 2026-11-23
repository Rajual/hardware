import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/templates/demo_scaffold.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

/// Template T3: Plantilla estándar para demos orientadas a acciones, captura
/// multimedia, sesiones de radio o almacenamiento.
class DsActionDemoTemplate extends StatelessWidget {
  const DsActionDemoTemplate({
    required this.title,
    required this.body,
    this.subscriptionActive,
    this.lifecycle,
    this.onOpenTheory,
    this.onBack,
    this.onDispose,
    this.actions = const [],
    this.padded = false,
    super.key,
  });

  final String title;
  final Widget body;
  final bool? subscriptionActive;
  final DemoLifecycleBinding? lifecycle;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final FutureOr<void> Function()? onDispose;
  final List<Widget> actions;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    return DemoScaffold(
      title: title,
      subscriptionActive: subscriptionActive,
      lifecycle: lifecycle,
      onOpenTheory: onOpenTheory,
      onBack: onBack,
      onDispose: onDispose,
      actions: actions,
      body: padded ? Padding(padding: DsSpacing.pagePadding, child: body) : body,
    );
  }
}
