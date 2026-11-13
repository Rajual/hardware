import '../entities/device_info.dart';
import '../failures/hardware_failure.dart';

/// MethodChannel propio (Pigeon). Tiempo máximo de 2 s.
abstract interface class DeviceInfoChannel {
  Future<Result<DeviceInfo>> getDeviceInfo();
}
