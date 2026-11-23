import Flutter
import UIKit

/// Implementación nativa de `DeviceInfoApi` (Pigeon).
final class DeviceInfoApiImpl: DeviceInfoApi {
  func getDeviceInfo() throws -> DeviceInfoDto {
    let device = UIDevice.current
    return DeviceInfoDto(
      model: device.model.isEmpty ? "unknown" : device.model,
      osVersion: "\(device.systemName) \(device.systemVersion)",
      manufacturer: "Apple"
    )
  }
}

enum DeviceInfoRegistrar {
  static func register(with messenger: FlutterBinaryMessenger) {
    DeviceInfoApiSetup.setUp(binaryMessenger: messenger, api: DeviceInfoApiImpl())
  }
}
