import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic platformViewsTheoryTopic = TheoryTopic(
  id: 'platform_views',
  title: 'Platform Views',
  summary:
      'Las Platform Views incrustan un componente de interfaz nativo '
      'dentro del árbol de widgets de Flutter. En Android se usa '
      'AndroidView y en iOS UiKitView, indicando un viewType registrado '
      'en el código nativo y unos parámetros de creación que se envían '
      'desde Dart, como el color y el texto. Son útiles para mapas, '
      'reproductores de video o vistas web que no existen en Flutter. '
      'Tienen un costo de rendimiento mayor que un widget normal, porque '
      'implican sincronización entre el compositor de Flutter y el sistema.',
  codeSnippet:
      'AndroidView(\n'
      "  viewType: 'hardware/native_view',\n"
      "  creationParams: {'color': 0xFF1565C0, 'text': 'Hola'},\n"
      '  creationParamsCodec: const StandardMessageCodec(),\n'
      ');',
  relatedDemo: ComponentId.platformViews,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'Nativo de Flutter: AndroidView / UiKitView + StandardMessageCodec.',
    androidConfig: 'MainActivity.kt: NativeViewRegistrar.register(flutterEngine) (TextView nativo).',
    iosConfig: 'AppDelegate.swift: NativeViewRegistrar.register(with: registrar) (UILabel nativo).',
    desktopOrWebNotes: 'Solo disponible en Android e iOS.',
    keyFiles: [
      'lib/features/platform_views/presentation/native_view.dart',
      'android/app/src/main/kotlin/com/example/hardware/NativeViewRegistrar.kt',
      'ios/Runner/NativeViewRegistrar.swift',
      'lib/features/platform_views/README.md',
    ],
  ),
);

const CodeInsight platformViewsCodeInsight = CodeInsight(
  id: 'platform_views',
  sourcePath:
      'lib/features/platform_views/platform/native/native_view_platform_io.dart',
  snippet: r'''
  if (defaultTargetPlatform == TargetPlatform.iOS) {
    return UiKitView(
      viewType: viewType,
      creationParams: params,
      creationParamsCodec: const StandardMessageCodec(),
      onPlatformViewCreated: onCreated,
    );
  }''',
  summaryLabel: 'Código que incrusta una vista nativa UiKitView/AndroidView en el árbol de Flutter',
  relatedDemo: ComponentId.platformViews,
);
