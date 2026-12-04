import Cocoa
import FlutterMacOS

enum TemperatureRegistrar {
  static func register(controller: FlutterViewController) {
    let channel = FlutterMethodChannel(
      name: "hardware/temperature",
      binaryMessenger: controller.engine.binaryMessenger
    )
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
