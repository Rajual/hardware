import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/theory_topic.dart';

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
);
