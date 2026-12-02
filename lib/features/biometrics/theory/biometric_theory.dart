import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/theory_topic.dart';

const TheoryTopic biometricTheoryTopic = TheoryTopic(
  id: 'biometrics',
  title: 'Autenticación biométrica y enclaves seguros',
  summary:
      'La autenticación biométrica (Touch ID, Face ID y BiometricPrompt en '
      'Android con FlutterFragmentActivity) se ejecuta de forma aislada dentro '
      'del enclave seguro o Trusted Execution Environment del procesador. '
      'La aplicación jamás recibe las plantillas criptográficas ni las '
      'imágenes de huellas o rostros del usuario, sino únicamente una '
      'confirmación booleana de éxito o un fallo tipado como bloqueo temporal, '
      'cancelación o ausencia de datos inscritos.',
  codeSnippet:
      'final auth = LocalAuthentication();\n'
      'final canCheck = await auth.canCheckBiometrics;\n'
      'if (canCheck) {\n'
      '  final didAuth = await auth.authenticate(\n'
      '    localizedReason: "Confirma tu identidad",\n'
      '    biometricOnly: true,\n'
      '  );\n'
      '}',
  relatedDemo: ComponentId.biometrics,
  nativeSetup: NativeSetupSpec(
    flutterDependencies: 'local_auth: ^3.0.1',
    androidConfig: 'MainActivity.kt DEBE extender FlutterFragmentActivity(). AndroidManifest.xml: USE_BIOMETRIC y uses-feature fingerprint.',
    iosConfig: 'Info.plist: NSFaceIDUsageDescription.',
    desktopOrWebNotes: 'Compatible con Touch ID (macOS) y Windows Hello.',
    keyFiles: [
      'lib/features/biometrics/data/real_biometric_service.dart',
      'android/app/src/main/kotlin/com/example/hardware/MainActivity.kt',
      'lib/features/biometrics/README.md',
    ],
  ),
);

const CodeInsight biometricsCodeInsight = CodeInsight(
  id: 'biometrics',
  sourcePath: 'lib/features/biometrics/data/real_biometric_service.dart',
  snippet: r'''
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: biometricOnly,
      );
      return right(ok);''',
  summaryLabel: 'Código que solicita autenticación biométrica en el enclave seguro del dispositivo',
  relatedDemo: ComponentId.biometrics,
);
