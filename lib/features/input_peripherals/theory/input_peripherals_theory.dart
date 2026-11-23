import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic inputPeripheralsTheory = TheoryTopic(
  id: 'input_peripherals',
  title: 'Periféricos de entrada',
  summary:
      'Los periféricos de entrada físicos como teclados externos USB o '
      'Bluetooth, ratones, trackpads y lápices ópticos (stylus) se integran en '
      'Flutter mediante HardwareKeyboard y los eventos de puntero tipados con '
      'PointerDeviceKind. Esto permite distinguir con precisión el tipo de '
      'periférico activo, inspeccionar teclas modificadoras en tiempo real y '
      'ofrecer navegación accesible tanto por teclado como por toque.',
  codeSnippet:
      'final kb = HardwareKeyboard.instance;\n'
      'final isShift = kb.isShiftPressed;\n'
      'final isControl = kb.isControlPressed;\n'
      'PointerDeviceKind.mouse => PointerKindLabel.mouse,',
  relatedDemo: ComponentId.inputPeripherals,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'Nativo de Flutter: KeyboardListener + Listener (cero plugins).',
    androidConfig: 'Sin configuración adicional en AndroidManifest.xml.',
    iosConfig: 'Info.plist: UIApplicationSupportsIndirectInputEvents=true.',
    desktopOrWebNotes: 'Compatible con Web, macOS, Windows y Linux.',
    keyFiles: [
      'lib/features/input_peripherals/presentation/view/input_peripherals_view.dart',
      'lib/features/input_peripherals/README.md',
    ],
  ),
);
