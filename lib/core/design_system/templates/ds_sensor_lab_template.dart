import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hardware/core/design_system/templates/demo_scaffold.dart';
import 'package:hardware/core/design_system/tokens/ds_spacing.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

/// Template T2: Plantilla estándar para demos de sensores con telemetría viva,
/// visualización, retos y controles de muestreo.
class DsSensorLabTemplate extends StatelessWidget {
  const DsSensorLabTemplate({
    required this.title,
    required this.sections,
    this.subscriptionActive,
    this.lifecycle,
    this.onOpenTheory,
    this.onBack,
    this.onDispose,
    this.actions = const [],
    super.key,
  });

  final String title;
  final List<Widget> sections;
  final bool? subscriptionActive;
  final DemoLifecycleBinding? lifecycle;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final FutureOr<void> Function()? onDispose;
  final List<Widget> actions;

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
      body: ListView.separated(
        padding: DsSpacing.pagePadding,
        itemCount: sections.length,
        separatorBuilder: (_, _) => const SizedBox(height: DsSpacing.lg),
        itemBuilder: (_, index) => sections[index],
      ),
    );
  }
}
