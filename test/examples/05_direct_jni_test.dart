import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/platform_channels/platform/android/jni_device_info_reader.dart';

void main() {
  group('Ejemplo 5: Testing de Direct JNI (package:jni / jnigen)', () {
    test('en hosts que no son Android devuelve UnsupportedFailure sin crashear', () {
      if (Platform.isAndroid) return;

      final result = readDeviceInfoViaDirectJni();

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<UnsupportedFailure>()),
        (_) => fail('Direct JNI solo puede ejecutarse sobre ART/JVM de Android'),
      );
    });
  });
}
