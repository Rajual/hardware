import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic audioTheoryTopic = TheoryTopic(
  id: 'audio',
  title: 'Captura y reproducción de audio',
  summary:
      'La captura de audio requiere permisos explícitos de micrófono '
      'y control riguroso del ciclo de vida. Los búferes de grabación '
      'deben liberarse de inmediato al salir de la pantalla o pasar '
      'a segundo plano. El nivel de amplitud se muestrea de forma controlada '
      'y las grabaciones temporales deben borrarse al finalizar para '
      'proteger la privacidad del usuario y no saturar el almacenamiento.',
  codeSnippet:
      'final recorder = AudioRecorder();\n'
      'if (await recorder.hasPermission()) {\n'
      '  await recorder.start(const RecordConfig(), path: path);\n'
      '  final amplitude = recorder.onAmplitudeChanged(interval);\n'
      '}\n'
      'await recorder.stop();\n'
      'await recorder.dispose();',
  relatedDemo: ComponentId.audio,
);
