import Cocoa
import FlutterMacOS

/// Coordinador de sondas nativas de hardware para macOS (`hardware/probes`).
/// Delega cada comprobación física a su sonda modular dentro del feature.
enum HardwareProbeRegistrar {
  static func register(controller: FlutterViewController) {
    let channel = FlutterMethodChannel(
      name: "hardware/probes",
      binaryMessenger: controller.engine.binaryMessenger
    )
    channel.setMethodCallHandler { call, result in
      guard call.method == "probeAll" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result([
        "biometrics": BiometricsProbe.probe(),
        "storage": StorageProbe.probe(),
        "connectivity": ConnectivityProbe.probe(),
        "platformChannels": PlatformChannelsProbe.probe(),
        "platformViews": PlatformViewsProbe.probe(),
        "temperature": TemperatureProbe.probe(),
      ])
    }
  }
}
