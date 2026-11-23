import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic multiTouchTheory = TheoryTopic(
  id: 'multi_touch',
  title: 'Multi-touch y pantalla',
  summary:
      'El subsistema de gestos táctiles procesa múltiples punteros '
      'independientes sobre el digitalizador capacitivo, permitiendo rastrear '
      'contactos simultáneos, pellizcos de zoom, rotaciones y arrastres con '
      'baja latencia. En paralelo, el SchedulerBinding permite medir la tasa '
      'de refresco real en hercios (Hz) con la que el motor gráfico de Flutter '
      'entrega los fotogramas a la pantalla del dispositivo.',
  codeSnippet:
      'PointerState reducePointers(PointerState state, PointerInput event) {\n'
      '  final int active = event.kind == PointerEventKind.down\n'
      '      ? state.active + 1\n'
      '      : (event.kind == PointerEventKind.up ? state.active - 1 : state.active);\n'
      '  return PointerState(active: active < 0 ? 0 : active, lastGesture: event.gesture);\n'
      '}',
  relatedDemo: ComponentId.multiTouch,
);
