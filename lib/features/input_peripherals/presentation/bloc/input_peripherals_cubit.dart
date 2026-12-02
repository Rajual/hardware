import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'input_peripherals_state.dart';

export 'input_peripherals_state.dart';

/// Plazo sin eventos tras el cual se avisa en móvil (Req. 10.13).
const Duration kNoPeripheralsNoticeDelay = Duration(seconds: 10);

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
