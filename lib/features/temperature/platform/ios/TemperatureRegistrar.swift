import Flutter
import Foundation

enum TemperatureRegistrar {
  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "hardware/temperature", binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      guard call.method == "readTemperature" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let state: String
      switch ProcessInfo.processInfo.thermalState {
      case .nominal: state = "nominal"
      case .fair: state = "fair"
      case .serious: state = "serious"
      case .critical: state = "critical"
      @unknown default: state = "nominal"
      }
      result([
        "celsius": nil,
        "thermalState": state,
        "source": "processInfo",
      ])
    }
  }
}
