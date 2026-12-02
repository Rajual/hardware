import 'package:equatable/equatable.dart';
import 'package:flutter/gestures.dart';

enum KeyModifier { shift, control, alt, meta }

enum PointerKindLabel { mouse, trackpad, touch, stylus, unknown }

PointerKindLabel pointerKindLabel(PointerDeviceKind kind) => switch (kind) {
  PointerDeviceKind.mouse => PointerKindLabel.mouse,
  PointerDeviceKind.trackpad => PointerKindLabel.trackpad,
  PointerDeviceKind.touch => PointerKindLabel.touch,
  PointerDeviceKind.stylus ||
  PointerDeviceKind.invertedStylus => PointerKindLabel.stylus,
  _ => PointerKindLabel.unknown,
};

class InputPeripheralsState extends Equatable {
  const InputPeripheralsState({
    this.lastKey,
    this.modifiers = const {},
    this.pointerPosition,
    this.pointerKind,
    this.wheelDelta = Offset.zero,
    this.secondaryClicks = 0,
    this.noPeripheralsNotice = false,
    this.subscribed = true,
  });

  final String? lastKey;
  final Set<KeyModifier> modifiers;
  final Offset? pointerPosition;
  final PointerKindLabel? pointerKind;

  /// Desplazamiento acumulado de la rueda del ratón.
  final Offset wheelDelta;
  final int secondaryClicks;

  /// Aviso de que no hay periféricos detectados (Req. 10.13).
  final bool noPeripheralsNotice;
  final bool subscribed;

  InputPeripheralsState copyWith({
    String? lastKey,
    Set<KeyModifier>? modifiers,
    Offset? pointerPosition,
    PointerKindLabel? pointerKind,
    Offset? wheelDelta,
    int? secondaryClicks,
    bool? noPeripheralsNotice,
    bool? subscribed,
  }) => InputPeripheralsState(
    lastKey: lastKey ?? this.lastKey,
    modifiers: modifiers ?? this.modifiers,
    pointerPosition: pointerPosition ?? this.pointerPosition,
    pointerKind: pointerKind ?? this.pointerKind,
    wheelDelta: wheelDelta ?? this.wheelDelta,
    secondaryClicks: secondaryClicks ?? this.secondaryClicks,
    noPeripheralsNotice: noPeripheralsNotice ?? this.noPeripheralsNotice,
    subscribed: subscribed ?? this.subscribed,
  );

  @override
  List<Object?> get props => [
    lastKey,
    modifiers,
    pointerPosition,
    pointerKind,
    wheelDelta,
    secondaryClicks,
    noPeripheralsNotice,
    subscribed,
  ];
}
