import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic nfcTheoryTopic = TheoryTopic(
  id: 'nfc',
  title: 'Near Field Communication (NFC)',
  summary:
      'Near Field Communication (NFC) permite la comunicación inalámbrica por '
      'inducción magnética a pocos centímetros de distancia. A través del '
      'estándar NDEF (NFC Data Exchange Format), la aplicación puede iniciar '
      'una sesión acotada para leer o escribir registros de texto en etiquetas '
      'pasivas, garantizando siempre el cierre de la sesión con stopSession '
      'tras cada operación o cancelación.',
  codeSnippet:
      'NfcManager.instance.startSession(\n'
      '  onDiscovered: (tag) async {\n'
      '    final ndef = Ndef.from(tag);\n'
      '    final message = await ndef?.read();\n'
      '  },\n'
      ');',
  relatedDemo: ComponentId.nfc,
);
