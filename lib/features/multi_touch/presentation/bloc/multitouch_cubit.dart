import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/pointer_rules.dart';
import '../../domain/pointer_state.dart';

export '../../domain/pointer_rules.dart';
export '../../domain/pointer_state.dart';

/// Cubit de la demo de multi-touch y gestos (Req. 7.9, 7.10).
///
/// Aplica [reducePointers] a cada evento: el contador de punteros activos se
/// actualiza de inmediato y el último gesto se conserva al retirar todos los
/// punteros.
class MultiTouchCubit extends Cubit<PointerState> {
  MultiTouchCubit() : super(const PointerState());

  void pointerDown() => _apply(const PointerInput.down());
  void pointerMove() => _apply(const PointerInput.move());
  void pointerUp() => _apply(const PointerInput.up());
  void pointerCancel() => _apply(const PointerInput.cancel());

  /// Registra un gesto reconocido sin alterar el contador.
  void gestureDetected(GestureKind gesture) =>
      _apply(PointerInput.move(gesture: gesture));

  void _apply(PointerInput event) {
    final next = reducePointers(state, event);
    if (next != state) emit(next);
  }
}
