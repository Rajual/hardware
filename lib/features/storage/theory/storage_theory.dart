import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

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
);
