import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Plazo sin eventos tras el cual se avisa en móvil (Req. 10.13).
const Duration kNoPeripheralsNoticeDelay = Duration(seconds: 10);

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

/// Cubit de la demo de periféricos de entrada (Req. 10.10-10.14).
///
/// En móvil ([isMobile]) arranca un temporizador de [noticeDelay]; si no
/// llega ningún evento de teclado ni de puntero, muestra el aviso.
class InputPeripheralsCubit extends Cubit<InputPeripheralsState> {
  InputPeripheralsCubit({
    required this.isMobile,
    this.noticeDelay = kNoPeripheralsNoticeDelay,
  }) : super(const InputPeripheralsState()) {
    if (isMobile) {
      _timer = Timer(noticeDelay, () {
        if (!_anyEvent && !isClosed) {
          emit(state.copyWith(noPeripheralsNotice: true));
        }
      });
    }
  }

  final bool isMobile;
  final Duration noticeDelay;
  Timer? _timer;
  bool _anyEvent = false;

  void _markEvent() {
    _anyEvent = true;
    _timer?.cancel();
    _timer = null;
  }

  /// Registra una tecla pulsada con los modificadores activos.
  void keyPressed(String keyLabel, Set<KeyModifier> modifiers) {
    if (isClosed) return;
    _markEvent();
    emit(
      state.copyWith(
        lastKey: keyLabel,
        modifiers: Set.unmodifiable(modifiers),
        noPeripheralsNotice: false,
      ),
    );
  }

  /// Registra un evento de puntero (movimiento, clic o contacto).
  void pointerEvent({
    required Offset position,
    required PointerDeviceKind kind,
    bool secondaryButton = false,
    bool isDown = false,
  }) {
    if (isClosed) return;
    _markEvent();
    emit(
      state.copyWith(
        pointerPosition: position,
        pointerKind: pointerKindLabel(kind),
        secondaryClicks: isDown && secondaryButton
            ? state.secondaryClicks + 1
            : null,
        noPeripheralsNotice: false,
      ),
    );
  }

  /// Registra un desplazamiento de la rueda.
  void wheel({
    required Offset position,
    required Offset scrollDelta,
    required PointerDeviceKind kind,
  }) {
    if (isClosed) return;
    _markEvent();
    emit(
      state.copyWith(
        pointerPosition: position,
        pointerKind: pointerKindLabel(kind),
        wheelDelta: state.wheelDelta + scrollDelta,
        noPeripheralsNotice: false,
      ),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    _timer = null;
    return super.close();
  }
}
