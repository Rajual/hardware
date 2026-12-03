import 'failure_rules.dart';

/// Textos compartidos en español para tarjetas educativas y de error.
abstract final class LearningTexts {
  static const String codeSource = 'Origen en el código';
  static const String openTheory = 'Ver teoría';
  static const String viewTheory = 'Ver teoría';
  static const String howCodeDoesItTitle = 'Cómo lo hace el código';
  static const String whatFailed = 'Qué ocurrió';
  static const String whyItFailed = 'Por qué ocurrió';
  static const String retry = 'Reintentar';
  static const String openSettings = 'Abrir ajustes';
  static const String technicalDetail = 'Detalle técnico';
  static const String showTechnicalDetail = 'Mostrar detalle técnico';
  static const String hideTechnicalDetail = 'Ocultar detalle técnico';

  static String failureCause(FailureCause cause) => switch (cause) {
    FailureCause.permissionDenied => 'Permiso denegado',
    FailureCause.unsupported => 'No soportado en este dispositivo',
    FailureCause.timeout => 'Tiempo de espera agotado',
    FailureCause.cancelled => 'Operación cancelada',
    FailureCause.lockedOutPermanent => 'Bloqueado permanentemente',
    FailureCause.lockedOutTemporary => 'Bloqueado temporalmente',
    FailureCause.notEnrolled => 'Sin biometría configurada',
    _ => 'Error inesperado',
  };

  static String action(SuggestedAction action) => switch (action) {
    SuggestedAction.retry => retry,
    SuggestedAction.openSettings => openSettings,
    SuggestedAction.waitAndRetry => 'Esperar y reintentar',
    SuggestedAction.enrollBiometrics => 'Configurar biometría',
    SuggestedAction.none => 'Entendido',
  };
}
