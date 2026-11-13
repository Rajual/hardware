import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/lifecycle/lifecycle_coordinator.dart';
import '../../core/lifecycle/pausable_subscription.dart';
import '../../core/theme/app_theme.dart';
import 'demo_lifecycle.dart';

/// Textos en español del envoltorio de las demos.
abstract final class DemoScaffoldStrings {
  static const String subscriptionActive = 'Suscripción activa';
  static const String subscriptionInactive = 'Suscripción inactiva';
  static const String theory = 'Teoría';
  static const String theoryTooltip = 'Abrir el tema teórico relacionado';
  static const String back = 'Volver';
}

/// Envoltorio común de las demos (Req. 2.7, 13.1, 13.8, 17.5, 17.6, 18.8).
///
/// - Muestra el indicador de suscripción activa/inactiva cuando
///   [subscriptionActive] no es nulo; se actualiza al reconstruirse el widget
///   con el nuevo valor.
/// - Ofrece un acceso visible al tema teórico mediante [onOpenTheory].
/// - Vuelve a la pantalla anterior con la tecla Escape.
/// - Ejecuta [onDispose] en `dispose` para cancelar suscripciones y liberar
///   controladores.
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

  /// Integración opcional con el `LifecycleCoordinator` (Req. 13.1-13.4,
  /// 13.8): registra la suscripción de la demo, y si la reanudación falla
  /// muestra el motivo y el indicador de suscripción inactiva.
  final DemoLifecycleBinding? lifecycle;

  final String title;
  final Widget body;

  /// Estado de la suscripción; `null` oculta el indicador.
  final bool? subscriptionActive;

  /// Abre el tema teórico relacionado; `null` oculta el acceso.
  final VoidCallback? onOpenTheory;

  /// Acción de Escape y del botón de volver. Por defecto `Navigator.maybePop`.
  final VoidCallback? onBack;

  /// Liberación de recursos al eliminar la demo (Req. 13.1).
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
    // Una suscripción que vuelve a estar activa limpia el fallo anterior.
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
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): _goBack},
      child: Focus(
        autofocus: true,
        child: FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Scaffold(
            appBar: AppBar(
              title: Text(widget.title),
              actions: [
                if (onTheory != null)
                  Semantics(
                    button: true,
                    label: DemoScaffoldStrings.theoryTooltip,
                    excludeSemantics: true,
                    child: TextButton.icon(
                      onPressed: onTheory,
                      icon: const Icon(Icons.menu_book),
                      label: const Text(DemoScaffoldStrings.theory),
                      style:
                          TextButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).appBarTheme.foregroundColor,
                            minimumSize: const Size(48, 48),
                          ).copyWith(
                            side: focusRingSide(
                              Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                    ),
                  ),
                ...widget.actions,
              ],
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.subscriptionActive != null || _resumeFailed)
                  _StatusBar(
                    subscriptionActive: _resumeFailed
                        ? false
                        : widget.subscriptionActive,
                  ),
                Expanded(child: widget.body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({required this.subscriptionActive});

  final bool? subscriptionActive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = subscriptionActive;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (active != null)
            Semantics(
              liveRegion: true,
              label: active
                  ? DemoScaffoldStrings.subscriptionActive
                  : DemoScaffoldStrings.subscriptionInactive,
              excludeSemantics: true,
              child: _Chip(
                icon: active ? Icons.sensors : Icons.sensors_off,
                text: active
                    ? DemoScaffoldStrings.subscriptionActive
                    : DemoScaffoldStrings.subscriptionInactive,
                background: active ? scheme.primary : scheme.error,
                foreground: active ? scheme.onPrimary : scheme.onError,
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: foreground, size: 20),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(fontSize: kMinFontSize, color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
