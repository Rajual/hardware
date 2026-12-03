import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic storageTheoryTopic = TheoryTopic(
  id: 'storage',
  title: 'Almacenamiento de archivos',
  summary:
      'Guardar y leer archivos en el dispositivo requiere conocer las rutas '
      'adecuadas de cada plataforma. El paquete path_provider resuelve directorios '
      'estándar como documentos de aplicación (persistentes) y directorio temporal '
      '(sujeto a limpieza del sistema). Las operaciones atómicas con archivos '
      'auxiliares (.tmp) previenen datos corruptos en cortes de energía o caídas.',
  codeSnippet:
      'final dir = await getApplicationDocumentsDirectory();\n'
      "final file = File('\${dir.path}/datos.txt');\n"
      "await file.writeAsString('contenido', flush: true);",
  relatedDemo: ComponentId.storage,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'path_provider: ^2.1.5',
    androidConfig: 'Sandbox interno privado; no requiere permisos externos.',
    iosConfig: 'Sandbox interno privado; no requiere claves en Info.plist.',
    desktopOrWebNotes: 'Compatible con macOS, Windows y Linux.',
    keyFiles: [
      'lib/features/storage/data/real_storage_service.dart',
      'lib/features/storage/README.md',
    ],
  ),
);

const CodeInsight storageCodeInsight = CodeInsight(
  id: 'storage',
  sourcePath: 'lib/features/storage/platform/native/real_storage_service_io.dart',
  snippet: r'''
  Future<File> _file(String name) async {
    final dir = await _directoryProvider();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }''',
  summaryLabel: 'Código que resuelve rutas dentro del sandbox privado provisto por path_provider',
  relatedDemo: ComponentId.storage,
);
