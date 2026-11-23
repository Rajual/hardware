import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

const TheoryTopic hapticsTheoryTopic = TheoryTopic(
  id: 'haptics',
  title: 'Háptica y vibración',
  summary:
      'La retroalimentación táctil mejora la accesibilidad y la experiencia '
      'de usuario al interactuar con botones y eventos del sistema. En Flutter, '
      'HapticFeedback provee respuestas predefinidas como clic de selección o '
      'impacto medio. Para vibraciones de duración personalizada o patrones de '
      'múltiples pulsos se recurre a plugins como vibration, requiriendo el '
      'permiso VIBRATE en Android.',
  codeSnippet:
      'await HapticFeedback.mediumImpact();\n'
      'if (await Vibration.hasVibrator()) {\n'
      '  await Vibration.vibrate(duration: 200);\n'
      '}',
  relatedDemo: ComponentId.haptics,
);
