import Foundation

enum TemperatureProbe {
  static func probe() -> [String: Any?] {
    ["outcome": "ok", "hardwareInfo": "macOS ProcessInfo.thermalState"]
  }
}
