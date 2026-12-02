import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import 'device_info.dart';

/// Firma del lector síncrono de `android.os.Build` vía Direct JNI (`package:jni`).
typedef DirectJniReader = Result<JniDeviceInfoSample> Function();

/// Fallback por defecto cuando no se inyecta el lector JNI real de la capa `data`.
Result<JniDeviceInfoSample> unsupportedDirectJniReader() => left(
  const UnsupportedFailure(
    'Direct JNI (package:jni) requiere el runtime ART/JVM de Android.',
  ),
);

/// Resultado cronometrado de una lectura directa vía JNI (`package:jni`).
class JniDeviceInfoSample extends Equatable {
  const JniDeviceInfoSample({
    required this.info,
    required this.elapsedMicros,
    required this.releasedRefs,
  });

  final DeviceInfo info;
  final int elapsedMicros;
  final int releasedRefs;

  @override
  List<Object?> get props => [info, elapsedMicros, releasedRefs];
}
