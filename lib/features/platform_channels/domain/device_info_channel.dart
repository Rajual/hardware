import 'package:hardware/core/foundation/hardware_failure.dart';
import 'device_info.dart';

/// MethodChannel propio (Pigeon). Tiempo máximo de 2 s.
abstract interface class DeviceInfoChannel {
  Future<Result<DeviceInfo>> getDeviceInfo();
}
