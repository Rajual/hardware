import 'package:hardware/core/foundation/hardware_failure.dart';

import '../domain/jni_device_info_sample.dart';

/// Implementación stub para plataformas sin `dart:io` (Web).
Result<JniDeviceInfoSample> readDeviceInfoViaDirectJni() =>
    unsupportedDirectJniReader();
