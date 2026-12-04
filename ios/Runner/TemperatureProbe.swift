import Foundation

enum TemperatureProbe {
  static func probe() -> [String: Any?] {
    ["present": true, "info": "ProcessInfo.thermalState iOS", "reason": nil]
  }
}
