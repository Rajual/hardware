import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/design_system/design_system.dart';

import '../bloc/input_peripherals_cubit.dart';

export '../bloc/input_peripherals_cubit.dart';

/// Textos en español de la demo de periféricos de entrada.
abstract final class InputPeripheralsStrings {
  static const String title = 'Periféricos de entrada';
  static const String instructions =
      'Pulsa teclas y mueve el ratón, el trackpad o el lápiz sobre el área.';
  static const String noPeripherals =
      'No se detectaron periféricos de entrada externos (teclado o ratón).';
  static const String key = 'Tecla';
  static const String modifiers = 'Modificadores';
  static const String none = 'Ninguno';
  static const String pointer = 'Puntero';
  static const String device = 'Dispositivo';
  static const String wheel = 'Rueda';
  static const String secondaryClicks = 'Clics secundarios';
  static const String area = 'Área de captura de entrada';

  static String modifier(KeyModifier m) => switch (m) {
    KeyModifier.shift => 'Shift',
    KeyModifier.control => 'Control',
    KeyModifier.alt => 'Alt',
    KeyModifier.meta => 'Meta',
  };

  static String kind(PointerKindLabel k) => switch (k) {
    PointerKindLabel.mouse => 'Ratón',
    PointerKindLabel.trackpad => 'Trackpad',
    PointerKindLabel.touch => 'Táctil',
    PointerKindLabel.stylus => 'Stylus',
    PointerKindLabel.unknown => 'Desconocido',
  };
}

/// Modificadores activos según el teclado de hardware actual.
Set<KeyModifier> activeModifiers() {
  final kb = HardwareKeyboard.instance;
  return {
    if (kb.isShiftPressed) KeyModifier.shift,
    if (kb.isControlPressed) KeyModifier.control,
    if (kb.isAltPressed) KeyModifier.alt,
    if (kb.isMetaPressed) KeyModifier.meta,
  };
}

/// Página de la demo: crea y cierra el [InputPeripheralsCubit] (Req. 10.14).
class InputPeripheralsDemoPage extends StatelessWidget {
  const InputPeripheralsDemoPage({
    required this.isMobile,
    this.noticeDelay = kNoPeripheralsNoticeDelay,
    this.onOpenTheory,
    this.onBack,
    super.key,
  });

  final bool isMobile;
  final Duration noticeDelay;
  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InputPeripheralsCubit>(
      create: (_) =>
          InputPeripheralsCubit(isMobile: isMobile, noticeDelay: noticeDelay),
      child: InputPeripheralsView(onOpenTheory: onOpenTheory, onBack: onBack),
    );
  }
}

/// Vista de periféricos de entrada (Stitch Feature 18: Inspector HID).
class InputPeripheralsView extends StatefulWidget {
  const InputPeripheralsView({this.onOpenTheory, this.onBack, super.key});

  final VoidCallback? onOpenTheory;
  final VoidCallback? onBack;

  @override
  State<InputPeripheralsView> createState() => _InputPeripheralsViewState();
}

class _InputPeripheralsViewState extends State<InputPeripheralsView> {
  final FocusNode _focus = FocusNode(debugLabel: 'input-peripherals-area');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent || event is KeyRepeatEvent) {
      final label = event.logicalKey.keyLabel.isNotEmpty
          ? event.logicalKey.keyLabel
          : event.logicalKey.debugName ?? 'Desconocida';
      context.read<InputPeripheralsCubit>().keyPressed(
        label,
        activeModifiers(),
      );
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        return KeyEventResult.ignored;
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<InputPeripheralsCubit>();
    return DemoScaffold(
      title: InputPeripheralsStrings.title,
      subscriptionActive: true,
      onOpenTheory: widget.onOpenTheory,
      onBack: widget.onBack,
      body: BlocBuilder<InputPeripheralsCubit, InputPeripheralsState>(
        builder: (context, state) {
          final ds = DsSemanticColors.of(context);
          final mods = state.modifiers.isEmpty
              ? InputPeripheralsStrings.none
              : state.modifiers
                    .map(InputPeripheralsStrings.modifier)
                    .join(', ');
          final pos = state.pointerPosition;
          return Column(
            children: [
              if (state.noPeripheralsNotice)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: DsBanner(
                    message: InputPeripheralsStrings.noPeripherals,
                    tone: DsTone.warning,
                  ),
                ),
              Expanded(
                child: Focus(
                  focusNode: _focus,
                  autofocus: true,
                  onKeyEvent: _onKey,
                  child: Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerHover: (e) => cubit.pointerEvent(
                      position: e.localPosition,
                      kind: e.kind,
                    ),
                    onPointerMove: (e) => cubit.pointerEvent(
                      position: e.localPosition,
                      kind: e.kind,
                    ),
                    onPointerDown: (e) {
                      _focus.requestFocus();
                      cubit.pointerEvent(
                        position: e.localPosition,
                        kind: e.kind,
                        isDown: true,
                        secondaryButton: (e.buttons & kSecondaryButton) != 0,
                      );
                    },
                    onPointerSignal: (e) {
                      if (e is PointerScrollEvent) {
                        cubit.wheel(
                          position: e.localPosition,
                          scrollDelta: e.scrollDelta,
                          kind: e.kind,
                        );
                      }
                    },
                    child: Semantics(
                      label: InputPeripheralsStrings.area,
                      liveRegion: true,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          width: double.infinity,
                          padding: DsSpacing.cardPadding,
                          decoration: BoxDecoration(
                            color: ds.highContrast
                                ? ds.neutralBg
                                : Colors.white,
                            borderRadius: DsRadius.lgAll,
                            border: Border.all(color: ds.subtleBorder),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const DsEyebrow(
                                text: 'INSPECTOR HID • TECLADO / PUNTERO',
                                showDot: true,
                              ),
                              const SizedBox(height: 6),
                              const Text(InputPeripheralsStrings.instructions),
                              const SizedBox(height: 16),
                              _Row(
                                InputPeripheralsStrings.key,
                                state.lastKey ?? '--',
                              ),
                              _Row(InputPeripheralsStrings.modifiers, mods),
                              _Row(
                                InputPeripheralsStrings.pointer,
                                pos == null
                                    ? '--'
                                    : '(${pos.dx.toStringAsFixed(0)}, '
                                          '${pos.dy.toStringAsFixed(0)})',
                              ),
                              _Row(
                                InputPeripheralsStrings.device,
                                state.pointerKind == null
                                    ? '--'
                                    : InputPeripheralsStrings.kind(
                                        state.pointerKind!,
                                      ),
                              ),
                              _Row(
                                InputPeripheralsStrings.wheel,
                                '(${state.wheelDelta.dx.toStringAsFixed(0)}, '
                                '${state.wheelDelta.dy.toStringAsFixed(0)})',
                              ),
                              _Row(
                                InputPeripheralsStrings.secondaryClicks,
                                '${state.secondaryClicks}',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        '$label: $value',
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontFeatures: DsTypography.tabularFigures,
        ),
      ),
    );
  }
}
