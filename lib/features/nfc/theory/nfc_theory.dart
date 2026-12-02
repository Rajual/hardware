import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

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
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'nfc_manager: ^4.1.1',
    androidConfig: 'AndroidManifest.xml: android.permission.NFC y uses-feature android.hardware.nfc (required=false).',
    iosConfig: 'Info.plist: NFCReaderUsageDescription + capacidad CoreNFC en Xcode.',
    desktopOrWebNotes: 'Solo disponible en Android e iOS.',
    keyFiles: [
      'lib/features/nfc/data/real_nfc_service.dart',
      'lib/features/nfc/platform/android/AndroidManifest.fragment.xml',
      'lib/features/nfc/README.md',
    ],
  ),
);

const CodeInsight nfcCodeInsight = CodeInsight(
  id: 'nfc',
  sourcePath: 'lib/features/nfc/data/real_nfc_service.dart',
  snippet: r'''
  Future<Result<NfcTagData>> readTag({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final r = await _runSession<NfcTagData>(timeout, (tag) async {
      final message = await _readMessage(tag);
      return NfcTagData(
        technology: _technology(tag),
        records: message?.records.map(_describeRecord).toList() ?? const [],
      );
    });
    return r;''',
  summaryLabel: 'Código que abre una sesión NFC con tiempo límite y decodifica los registros NDEF',
  relatedDemo: ComponentId.nfc,
);
