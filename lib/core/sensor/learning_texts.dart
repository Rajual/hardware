import 'package:hardware/core/sensor/challenge_engine.dart';
import 'package:hardware/core/sensor/failure_rules.dart';

/// Textos compartidos en español para tarjetas genéricas de retos, fallos
/// e inspección de código.
abstract final class LearningTexts {
  static String failureCause(FailureCause cause) => switch (cause) {
    FailureCause.permissionDenied =>
      'La aplicación no tiene permiso para usar este hardware.',
    FailureCause.unsupported =>
      'Este dispositivo o esta plataforma no incluye este hardware.',
    FailureCause.timeout => 'El hardware tardó demasiado en responder.',
    FailureCause.cancelled => 'La operación se canceló antes de terminar.',
    FailureCause.lockedOutTemporary =>
      'Hubo demasiados intentos fallidos y el acceso está bloqueado por un rato.',
    FailureCause.lockedOutPermanent =>
      'Hubo demasiados intentos fallidos y el acceso quedó bloqueado hasta que desbloquees el teléfono con tu código.',
    FailureCause.notEnrolled =>
      'No hay ninguna huella ni rostro registrado en el dispositivo.',
    FailureCause.deviceBusy =>
      'Otra aplicación está usando este hardware en este momento.',
    FailureCause.io => 'Ocurrió un problema al comunicarse con el hardware.',
    FailureCause.unknown => 'Ocurrió un problema inesperado.',
  };

  static String action(SuggestedAction action) => switch (action) {
    SuggestedAction.retry => 'Reintentar',
    SuggestedAction.openSettings => 'Abrir ajustes del sistema',
    SuggestedAction.waitAndRetry => 'Espera un momento y reintenta',
    SuggestedAction.enrollBiometrics =>
      'Registra una huella o un rostro en los ajustes',
    SuggestedAction.none => 'No hay nada que hacer en este dispositivo',
  };

  static const String technicalDetail = 'Detalle técnico';
  static const String howCodeDoesItTitle = 'Cómo lo hace el código';
  static const String viewTheory = 'Ver teoría';
  static const String challengeTitle = 'Pruébalo';
  static const String start = 'Iniciar';
  static const String skip = 'Omitir';
  static const String retry = 'Reintentar';
  static const String reset = 'Reiniciar';
  static const String stepCompleted = 'Paso completado';
  static const String stepTimedOut = 'Se acabó el tiempo del paso';
  static const String challengeCompleted = 'Reto completado';

  static String stepStatus(StepStatus status) => switch (status) {
    StepStatus.pending => 'Pendiente',
    StepStatus.inProgress => 'En curso',
    StepStatus.completed => 'Completado',
    StepStatus.timedOut => 'Tiempo agotado',
    StepStatus.skipped => 'Omitido',
  };

  /// Progreso del paso como porcentaje entero para lectores de pantalla.
  static String progressPercent(double progress) {
    final clamped = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
    return '${(clamped * 100).round()} %';
  }
}
