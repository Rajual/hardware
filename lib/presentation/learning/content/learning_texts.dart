import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/entities/learning/failure_explanation.dart';
import 'package:hardware/domain/entities/learning/interpretation.dart';

/// Catálogo centralizado de textos en español de la experiencia interactiva.
///
/// El dominio devuelve claves (enumeraciones) y números; aquí se traducen a
/// texto. Todos los `switch` son exhaustivos: añadir una clave sin texto
/// produce un error de compilación.
abstract final class LearningTexts {
  // ---------------------------------------------------------------------
  // Instrucciones de paso (una sola acción por frase).
  // ---------------------------------------------------------------------

  static String stepInstruction(StepKey key) {
    switch (key) {
      case StepKey.accelFlat:
        return 'Coloca el teléfono plano sobre una mesa.';
      case StepKey.accelTilt:
        return 'Inclina el teléfono hacia un lado.';
      case StepKey.walk20m:
        return 'Camina 20 metros.';
      case StepKey.lightCover:
        return 'Tapa el sensor de luz con la mano.';
      case StepKey.lightUncover:
        return 'Quita la mano del sensor de luz.';
    }
  }

  // ---------------------------------------------------------------------
  // Interpretaciones ("¿Qué estoy viendo?").
  // ---------------------------------------------------------------------

  /// Traduce una clave de interpretación a una frase en español.
  ///
  /// [values] son los valores numéricos asociados que entrega el dominio. Si
  /// faltan, se usa 0 para no fallar.
  static String interpretation(
    InterpretationKey key, {
    List<double> values = const [],
  }) {
    final v = values.isEmpty ? 0.0 : values.first;
    switch (key) {
      case InterpretationKey.accelFlat:
        return '${_n(v)} m/s² en Z: el teléfono está plano.';
      case InterpretationKey.accelTilted:
        return 'El teléfono está inclinado ${_n(v, 0)}° respecto de la '
            'posición plana.';
      case InterpretationKey.accelFreeFall:
        return 'La fuerza medida es de solo ${_n(v)} m/s²: el teléfono está '
            'en caída libre o casi.';
      case InterpretationKey.accelUnusual:
        return 'La fuerza medida es de ${_n(v)} m/s², un valor poco común.';
      case InterpretationKey.luxDark:
        return '${_n(v, 0)} lx: está oscuro.';
      case InterpretationKey.luxIndoor:
        return '${_n(v, 0)} lx: es una luz de interior.';
      case InterpretationKey.luxBright:
        return '${_n(v, 0)} lx: hay luz intensa o sol.';
      case InterpretationKey.gpsLowAccuracy:
        return 'La precisión es de ${_n(v, 0)} m: la posición es poco '
            'fiable.';
      case InterpretationKey.gpsGoodAccuracy:
        return 'La precisión es de ${_n(v, 0)} m: la posición es fiable.';
      case InterpretationKey.gyroStill:
        return '${_n(v)} rad/s: el teléfono casi no gira.';
      case InterpretationKey.gyroRotating:
        return '${_n(v)} rad/s: el teléfono está girando.';
      case InterpretationKey.magNormal:
        return '${_n(v, 0)} µT: es un campo magnético normal.';
      case InterpretationKey.magInterference:
        return '${_n(v, 0)} µT: hay posible interferencia magnética.';
      case InterpretationKey.baroNormal:
        return '${_n(v, 0)} hPa: es una presión atmosférica normal.';
      case InterpretationKey.baroUnusual:
        return '${_n(v, 0)} hPa: es una presión poco común.';
      case InterpretationKey.proxNear:
        return 'Hay un objeto cerca del sensor.';
      case InterpretationKey.proxFar:
        return 'No hay ningún objeto cerca del sensor.';
      case InterpretationKey.audioQuiet:
        return '${_n(v, 0)} dB: hay silencio.';
      case InterpretationKey.audioConversation:
        return '${_n(v, 0)} dB: es un nivel de conversación.';
      case InterpretationKey.audioLoud:
        return '${_n(v, 0)} dB: el ambiente es ruidoso.';
      case InterpretationKey.waiting:
        return waitingForData;
    }
  }

  /// Causa posible cuando el valor es inusual (Req. 5.6).
  static String unusualCause(InterpretationKey key) {
    switch (key) {
      case InterpretationKey.accelFlat:
      case InterpretationKey.accelTilted:
      case InterpretationKey.accelFreeFall:
      case InterpretationKey.accelUnusual:
        return 'Puede deberse a un golpe, una sacudida fuerte o una caída.';
      case InterpretationKey.luxDark:
      case InterpretationKey.luxIndoor:
      case InterpretationKey.luxBright:
        return 'Puede deberse a una mano o un objeto que tapa el sensor.';
      case InterpretationKey.gpsLowAccuracy:
      case InterpretationKey.gpsGoodAccuracy:
        return 'Puede deberse a edificios, techos o poca señal de satélites.';
      case InterpretationKey.gyroStill:
      case InterpretationKey.gyroRotating:
        return 'Puede deberse a un giro brusco del teléfono.';
      case InterpretationKey.magNormal:
      case InterpretationKey.magInterference:
        return 'Puede deberse a imanes, metal, altavoces o cables cercanos.';
      case InterpretationKey.baroNormal:
      case InterpretationKey.baroUnusual:
        return 'Puede deberse a un cambio rápido de altura o a una puerta o '
            'ventilación cercana.';
      case InterpretationKey.proxNear:
      case InterpretationKey.proxFar:
        return 'Puede deberse a una funda o a suciedad sobre el sensor.';
      case InterpretationKey.audioQuiet:
      case InterpretationKey.audioConversation:
      case InterpretationKey.audioLoud:
        return 'Puede deberse a un ruido fuerte cerca del micrófono.';
      case InterpretationKey.waiting:
        return '';
    }
  }

  // ---------------------------------------------------------------------
  // Categorías.
  // ---------------------------------------------------------------------

  static String lightCategory(LightCategory category) {
    switch (category) {
      case LightCategory.dark:
        return 'Oscuro';
      case LightCategory.indoor:
        return 'Interior';
      case LightCategory.bright:
        return 'Luz intensa o sol';
    }
  }

  static String audioCategory(AudioCategory category) {
    switch (category) {
      case AudioCategory.quiet:
        return 'Silencio';
      case AudioCategory.conversation:
        return 'Conversación';
      case AudioCategory.loud:
        return 'Ruidoso';
    }
  }

  static String cardinal(Cardinal cardinal) {
    switch (cardinal) {
      case Cardinal.n:
        return 'Norte';
      case Cardinal.ne:
        return 'Noreste';
      case Cardinal.e:
        return 'Este';
      case Cardinal.se:
        return 'Sureste';
      case Cardinal.s:
        return 'Sur';
      case Cardinal.sw:
        return 'Suroeste';
      case Cardinal.w:
        return 'Oeste';
      case Cardinal.nw:
        return 'Noroeste';
    }
  }

  // ---------------------------------------------------------------------
  // Unidades y rangos normales por hardware.
  // ---------------------------------------------------------------------

  static String unitName(ComponentId component) {
    switch (component) {
      case ComponentId.accelerometer:
        return 'metros por segundo al cuadrado (m/s²)';
      case ComponentId.gyroscope:
        return 'radianes por segundo (rad/s)';
      case ComponentId.magnetometer:
        return 'microtesla (µT)';
      case ComponentId.barometer:
        return 'hectopascales (hPa)';
      case ComponentId.lightSensor:
        return 'lux (lx)';
      case ComponentId.audio:
        return 'decibelios (dB)';
      case ComponentId.gps:
        return 'metros (m)';
      case ComponentId.proximity:
        return 'cerca o lejos';
      case ComponentId.battery:
        return 'porcentaje (%)';
      case ComponentId.camera:
      case ComponentId.biometrics:
      case ComponentId.connectivity:
      case ComponentId.ble:
      case ComponentId.nfc:
      case ComponentId.haptics:
      case ComponentId.multiTouch:
      case ComponentId.storage:
      case ComponentId.inputPeripherals:
      case ComponentId.platformChannels:
      case ComponentId.ffi:
      case ComponentId.platformViews:
        return 'sin unidad';
    }
  }

  static String rangeNote(ComponentId component) {
    switch (component) {
      case ComponentId.accelerometer:
        return 'En reposo, la suma de los tres ejes ronda 9.8 m/s², la '
            'gravedad terrestre.';
      case ComponentId.gyroscope:
        return 'En reposo marca cerca de 0 rad/s; un giro normal de la mano '
            'queda por debajo de 6 rad/s.';
      case ComponentId.magnetometer:
        return 'El campo terrestre normal va de 25 a 65 µT.';
      case ComponentId.barometer:
        return 'Al nivel del mar la presión normal ronda 1013 hPa y baja '
            'con la altura.';
      case ComponentId.lightSensor:
        return 'Menos de 10 lx es oscuro; hasta 1000 lx es interior; más '
            'de 1000 lx es luz intensa o sol.';
      case ComponentId.audio:
        return 'Un cuarto en silencio ronda 30 dB y una conversación ronda '
            '60 dB.';
      case ComponentId.gps:
        return 'Una precisión de 30 m o menos se considera fiable.';
      case ComponentId.proximity:
        return 'El sensor solo distingue entre cerca y lejos.';
      case ComponentId.battery:
        return 'El nivel va de 0 % a 100 %.';
      case ComponentId.camera:
      case ComponentId.biometrics:
      case ComponentId.connectivity:
      case ComponentId.ble:
      case ComponentId.nfc:
      case ComponentId.haptics:
      case ComponentId.multiTouch:
      case ComponentId.storage:
      case ComponentId.inputPeripherals:
      case ComponentId.platformChannels:
      case ComponentId.ffi:
      case ComponentId.platformViews:
        return 'Este componente no tiene un rango numérico normal.';
    }
  }

  // ---------------------------------------------------------------------
  // Explicación de fallos.
  // ---------------------------------------------------------------------

  static String failureCause(FailureCause cause) {
    switch (cause) {
      case FailureCause.permissionDenied:
        return 'La aplicación no tiene permiso para usar este hardware.';
      case FailureCause.unsupported:
        return 'Este dispositivo o esta plataforma no incluye este '
            'hardware.';
      case FailureCause.timeout:
        return 'El hardware tardó demasiado en responder.';
      case FailureCause.cancelled:
        return 'La operación se canceló antes de terminar.';
      case FailureCause.lockedOutTemporary:
        return 'Hubo demasiados intentos fallidos y el acceso está '
            'bloqueado por un rato.';
      case FailureCause.lockedOutPermanent:
        return 'Hubo demasiados intentos fallidos y el acceso quedó '
            'bloqueado hasta que desbloquees el teléfono con tu código.';
      case FailureCause.notEnrolled:
        return 'No hay ninguna huella ni rostro registrado en el '
            'dispositivo.';
      case FailureCause.deviceBusy:
        return 'Otra aplicación está usando este hardware en este '
            'momento.';
      case FailureCause.io:
        return 'Ocurrió un problema al comunicarse con el hardware.';
      case FailureCause.unknown:
        return 'Ocurrió un problema inesperado.';
    }
  }

  static String action(SuggestedAction action) {
    switch (action) {
      case SuggestedAction.retry:
        return 'Reintentar';
      case SuggestedAction.openSettings:
        return 'Abrir ajustes del sistema';
      case SuggestedAction.waitAndRetry:
        return 'Espera un momento y reintenta';
      case SuggestedAction.enrollBiometrics:
        return 'Registra una huella o un rostro en los ajustes';
      case SuggestedAction.none:
        return 'No hay nada que hacer en este dispositivo';
    }
  }

  // ---------------------------------------------------------------------
  // Etiquetas y avisos.
  // ---------------------------------------------------------------------

  static const String whatAmISeeingTitle = '¿Qué estoy viendo?';
  static const String waitingForData = 'Esperando datos del sensor';
  static const String noData = 'Sin datos';
  static const String unusualValue = 'Valor inusual';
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

  static String stepStatus(StepStatus status) {
    switch (status) {
      case StepStatus.pending:
        return 'Pendiente';
      case StepStatus.inProgress:
        return 'En curso';
      case StepStatus.completed:
        return 'Completado';
      case StepStatus.timedOut:
        return 'Tiempo agotado';
      case StepStatus.skipped:
        return 'Omitido';
    }
  }

  static const String gpsTrailPrivacyNotice =
      'El rastro se dibuja solo en la memoria de la aplicación, en metros '
      'desde tu primer punto. No se guarda ni se envía.';
  static const String magneticInterferenceNotice =
      'Posible interferencia magnética: aleja el teléfono de metal e '
      'imanes.';
  static const String noVibratorNotice =
      'Este dispositivo no tiene motor de vibración.';

  /// Progreso del paso como porcentaje entero para lectores de pantalla.
  static String progressPercent(double progress) {
    final clamped = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
    return '${(clamped * 100).round()} %';
  }

  static String _n(double value, [int decimals = 1]) {
    if (!value.isFinite) return '0';
    return value.toStringAsFixed(decimals);
  }
}
