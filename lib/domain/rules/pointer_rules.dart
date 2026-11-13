import 'package:hardware/domain/entities/pointer_state.dart';

/// Tipo de evento de puntero (Requisito 7.9).
enum PointerEventKind { down, move, up, cancel }

/// Evento de puntero independiente de Flutter.
///
/// [gesture] es opcional: cuando se indica, el reductor lo conserva como
/// último gesto reconocido (toque, doble toque, pellizco, rotación, arrastre).
class PointerInput {
  const PointerInput(this.kind, {this.gesture});

  const PointerInput.down({GestureKind? gesture})
    : this(PointerEventKind.down, gesture: gesture);
  const PointerInput.move({GestureKind? gesture})
    : this(PointerEventKind.move, gesture: gesture);
  const PointerInput.up({GestureKind? gesture})
    : this(PointerEventKind.up, gesture: gesture);
  const PointerInput.cancel({GestureKind? gesture})
    : this(PointerEventKind.cancel, gesture: gesture);

  final PointerEventKind kind;
  final GestureKind? gesture;
}

/// Reduce un evento de puntero sobre [state].
///
/// - `down` incrementa los punteros activos.
/// - `up` y `cancel` los decrementan, sin bajar nunca de 0.
/// - `move` no cambia el contador.
/// - El último gesto se conserva salvo que el evento traiga uno nuevo.
PointerState reducePointers(PointerState state, PointerInput event) {
  final int active;
  switch (event.kind) {
    case PointerEventKind.down:
      active = state.active + 1;
    case PointerEventKind.up:
    case PointerEventKind.cancel:
      active = state.active > 0 ? state.active - 1 : 0;
    case PointerEventKind.move:
      active = state.active;
  }
  return PointerState(
    active: active,
    lastGesture: event.gesture ?? state.lastGesture,
  );
}

/// Tasa de refresco en Hz a partir de duraciones de fotograma (Requisito 7.11).
///
/// Devuelve `1e6 / promedio(µs)`; 0 si la lista está vacía o el promedio
/// no es positivo.
double refreshRateHz(List<Duration> frameDurations) {
  if (frameDurations.isEmpty) return 0;
  final totalMicros = frameDurations.fold<int>(
    0,
    (sum, d) => sum + d.inMicroseconds,
  );
  final averageMicros = totalMicros / frameDurations.length;
  if (averageMicros <= 0) return 0;
  return 1000000 / averageMicros;
}
