import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hardware/core/design_system/components/ds_badge.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/design_system/theme/ds_colors.dart';
import 'package:hardware/core/design_system/theme/ds_spacing.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

/// Textos en español del envoltorio de las demos.
abstract final class DemoScaffoldStrings {
  static const String subscriptionActive = 'Suscripción activa';
  static const String subscriptionInactive = 'Suscripción inactiva';
  static const String theory = 'Teoría';
  static const String theoryTooltip = 'Abrir el tema teórico relacionado';
  static const String back = 'Volver';
}

/// Envoltorio común de las demos (,
///.
///
/// - Muestra el indicador de suscripción activa/inactiva ([DsLiveIndicator])
/// cuando [subscriptionActive] no es nulo; se actualiza al reconstruirse.
/// - Ofrece un acceso visible al tema teórico mediante [onOpenTheory].
/// - Vuelve a la pantalla anterior con la tecla Escape.
/// - Ejecuta [onDispose] en `dispose` para cancelar suscripciones.
class DemoScaffold extends StatefulWidget {
  const DemoScaffold({
    required this.title,
    required this.body,
    this.subscriptionActive,
    this.onOpenTheory,
    this.onBack,
    this.onDispose,
    this.lifecycle,
    this.actions = const [],
    super.key,
  });

  final DemoLifecycleBinding? lifecycle;
  final String title;
  final Widget body;
  final bool? subscriptionActive;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;
  final FutureOr<void> Function()? onDispose;
  final List<Widget> actions;

  @override
  State<DemoScaffold> createState() => _DemoScaffoldState();
}

class _DemoScaffoldState extends State<DemoScaffold> {
  PausableSubscription? _subscription;
  StreamSubscription<ResumeFailure>? _failureSub;
  LifecycleCoordinator? _coordinator;
  bool _resumeFailed = false;

  @override
  void initState() {
    super.initState();
    _attach();
  }

  void _attach() {
    final binding = widget.lifecycle;
    final coordinator = binding?.coordinator;
    if (binding == null || coordinator == null) return;
    _coordinator = coordinator;
    final subscription = binding.createSubscription();
    _subscription = subscription;
    coordinator.register(subscription);
    _failureSub = coordinator.failures
        .where((f) => f.subscriptionName == binding.name)
        .listen(_onResumeFailure);
  }

  void _detach() {
    unawaited(_failureSub?.cancel());
    _failureSub = null;
    final subscription = _subscription;
    if (subscription != null) _coordinator?.unregister(subscription);
    _subscription = null;
    _coordinator = null;
  }

  void _onResumeFailure(ResumeFailure failure) {
    if (!mounted) return;
    setState(() => _resumeFailed = true);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text(
          DemoLifecycleStrings.resumeFailed(
            failure.subscriptionName,
            failure.reason,
          ),
          style: const TextStyle(fontSize: kMinFontSize),
        ),
      ),
    );
  }

  @override
  void didUpdateWidget(DemoScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCoordinator = oldWidget.lifecycle?.coordinator;
    final newCoordinator = widget.lifecycle?.coordinator;
    if (oldCoordinator != newCoordinator ||
        oldWidget.lifecycle?.name != widget.lifecycle?.name) {
      _detach();
      _attach();
    }
    if (_resumeFailed &&
        widget.subscriptionActive == true &&
        oldWidget.subscriptionActive != true) {
      _resumeFailed = false;
    }
  }

  void _goBack() {
    final onBack = widget.onBack;
    if (onBack != null) {
      onBack();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  void dispose() {
    _detach();
    final result = widget.onDispose?.call();
    if (result is Future<void>) {
      unawaited(result.catchError((Object _) {}));
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onTheory = widget.onOpenTheory;
    final ds = DsSemanticColors.of(context);
    final active = _resumeFailed ? false : widget.subscriptionActive;

    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _goBack},
      child: Focus(
        autofocus: true,
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Flexible(
                    child: Text(
                      widget.title,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (active != null) ...[
                    const SizedBox(width: DsSpacing.sm),
                    DsLiveIndicator(
                      active: active,
                      activeLabel: DemoScaffoldStrings.subscriptionActive,
                      inactiveLabel: DemoScaffoldStrings.subscriptionInactive,
                    ),
                  ],
                ],
              ),
              actions: [
                if (onTheory != null)
                  Semantics(
                    button: true,
                    label: DemoScaffoldStrings.theoryTooltip,
                    excludeSemantics: true,
                    child: TextButton.icon(
                      onPressed: onTheory,
                      icon: const Icon(Icons.menu_book_outlined, size: 18),
                      label: const Text(DemoScaffoldStrings.theory),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(
                          context,
                        ).appBarTheme.foregroundColor,
                        minimumSize: const Size(48, 48),
                      ),
                    ),
                  ),
                ...widget.actions,
              ],
            ),
            body: widget.body,
          ),
        ),
      ),
    );
  }
}

/// Indicador visual y semántico de suscripción activa/inactiva
///.
class DsLiveIndicator extends StatelessWidget {
  const DsLiveIndicator({
    required this.active,
    this.activeLabel = 'Suscripción activa',
    this.inactiveLabel = 'Suscripción inactiva',
    super.key,
  });

  final bool active;
  final String activeLabel;
  final String inactiveLabel;

  @override
  Widget build(BuildContext context) {
    final text = active ? activeLabel : inactiveLabel;
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: DsBadge(
        label: text,
        tone: active ? DsTone.success : DsTone.danger,
        icon: active ? Icons.sensors : Icons.sensors_off,
      ),
    );
  }
}

/// Plantilla estándar para demos de sensores con telemetría viva,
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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          if (w >= 1024 && sections.length >= 2) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: sections.first),
                      const SizedBox(width: DsSpacing.lg),
                      Expanded(
                        flex: 2,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 1; i < sections.length; i++) ...[
                              sections[i],
                              if (i < sections.length - 1)
                                const SizedBox(height: DsSpacing.md),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final maxW = w >= 600 ? 720.0 : double.infinity;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxW),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: sections.length,
                separatorBuilder: (_, _) => const SizedBox(height: DsSpacing.md),
                itemBuilder: (_, index) => sections[index],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Plantilla estándar para demos orientadas a acciones, captura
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
    this.maxWidth = 960,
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
  final double maxWidth;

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
      body: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: padded
                ? Padding(
                    padding: constraints.maxWidth >= 720
                        ? const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 20,
                          )
                        : DsSpacing.pagePadding,
                    child: body,
                  )
                : body,
          ),
        ),
      ),
    );
  }
}
