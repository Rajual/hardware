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
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'record: ^6.2.1, audioplayers: ^6.7.1, path_provider: ^2.1.5, permission_handler: 12.0.1',
    androidConfig: 'AndroidManifest.xml: RECORD_AUDIO y uses-feature android.hardware.microphone (required=false).',
    iosConfig: 'Info.plist: NSMicrophoneUsageDescription. Podfile: PERMISSION_MICROPHONE=1.',
    desktopOrWebNotes: 'macOS: com.apple.security.device.audio-input en entitlements.',
    keyFiles: [
      'lib/features/audio/data/real_audio_recorder_service.dart',
      'lib/features/audio/platform/android/AndroidManifest.fragment.xml',
      'lib/features/audio/README.md',
    ],
  ),
);
