import 'dart:io' show Platform;

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../data/android_build_jni_bindings.g.dart';
import '../../domain/device_info.dart';
import '../../domain/jni_device_info_sample.dart';

/// Ejecuta la lectura síncrona directa de `android.os.Build` vía `package:jni`
/// (`AndroidBuildJniBindings.readBuildFields`), midiendo la latencia en µs
/// y liberando las referencias globales JNI mediante `Arena`.
Result<JniDeviceInfoSample> readDeviceInfoViaDirectJni() {
  if (!Platform.isAndroid) {
    return left(
      const UnsupportedFailure(
        'Direct JNI (package:jni) requiere el runtime ART/JVM de Android.',
      ),
    );
  }
  try {
    final watch = Stopwatch()..start();
    final snap = AndroidBuildJniBindings.readBuildFields();
    watch.stop();
    final info = DeviceInfo.fromMap({
      'model': snap.model,
      'osVersion': snap.osRelease,
      'manufacturer': snap.manufacturer,
    });
    return right(
      JniDeviceInfoSample(
        info: info,
        elapsedMicros: watch.elapsedMicroseconds,
        releasedRefs: snap.releasedRefs,
      ),
    );
  } catch (e) {
    return left(
      UnsupportedFailure('Runtime JNI no disponible en este entorno: $e'),
    );
  }
}
