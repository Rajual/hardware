import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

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
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'Nativo de Flutter: Listener + SchedulerBinding (cero plugins).',
    androidConfig: 'Sin configuración adicional en AndroidManifest.xml.',
    iosConfig: 'Info.plist: CADisableMinimumFrameDurationOnPhone=true para 120 Hz ProMotion.',
    desktopOrWebNotes: 'Compatible con todas las plataformas.',
    keyFiles: [
      'lib/features/multi_touch/presentation/view/multitouch_view.dart',
      'lib/features/multi_touch/README.md',
    ],
  ),
);

const CodeInsight multiTouchCodeInsight = CodeInsight(
  id: 'multi_touch',
  sourcePath: 'lib/features/multi_touch/presentation/view/multitouch_view.dart',
  snippet: r'''
              child: Listener(
                onPointerDown: (_) => cubit.pointerDown(),
                onPointerMove: (_) => cubit.pointerMove(),
                onPointerUp: (_) => cubit.pointerUp(),
                onPointerCancel: (_) => cubit.pointerCancel(),''',
  summaryLabel: 'Código que captura eventos crudos multi-touch mediante Listener sin arena de gestos',
  relatedDemo: ComponentId.multiTouch,
);
