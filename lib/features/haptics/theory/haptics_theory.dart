import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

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
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'vibration: ^3.1.8 + HapticFeedback (package:flutter/services.dart)',
    androidConfig: 'AndroidManifest.xml: android.permission.VIBRATE.',
    iosConfig: 'Taptic Engine nativo; no requiere claves en Info.plist.',
    desktopOrWebNotes: 'Solo disponible en Android e iOS.',
    keyFiles: [
      'lib/features/haptics/data/real_haptics_service.dart',
      'lib/features/haptics/platform/android/AndroidManifest.fragment.xml',
      'lib/features/haptics/README.md',
    ],
  ),
);

const CodeInsight hapticsCodeInsight = CodeInsight(
  id: 'haptics',
  sourcePath: 'lib/features/haptics/data/real_haptics_service.dart',
  snippet: r'''
  @override
  Future<Result<void>> feedback(HapticFeedbackKind kind) => guard(() async {
    switch (kind) {
      case HapticFeedbackKind.vibrate:
        await HapticFeedback.vibrate();
      case HapticFeedbackKind.mediumImpact:
        await HapticFeedback.mediumImpact();
      case HapticFeedbackKind.selectionClick:
        await HapticFeedback.selectionClick();
    }''',
  summaryLabel: 'Código que dispara retroalimentación háptica nativa con HapticFeedback',
  relatedDemo: ComponentId.haptics,
);
