import Flutter

/// Coordinador de sondas nativas de hardware para iOS (`hardware/probes`).
/// Delega cada comprobación física a su sonda modular dentro del feature.
enum HardwareProbeRegistrar {
  static let channelName = "hardware/probes"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      if call.method == "probeAll" {
        result(probeAll())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func probeAll() -> [String: [String: Any?]] {
    [
      "biometrics": BiometricsProbe.probe(),
      "accelerometer": AccelerometerProbe.probe(),
      "gps": GpsProbe.probe(),
      "camera": CameraProbe.probe(),
      "gyroscope": GyroscopeProbe.probe(),
      "magnetometer": MagnetometerProbe.probe(),
      "barometer": BarometerProbe.probe(),
      "connectivity": ConnectivityProbe.probe(),
      "ble": BleProbe.probe(),
      "nfc": NfcProbe.probe(),
      "audio": AudioProbe.probe(),
      "haptics": HapticsProbe.probe(),
      "lightSensor": LightSensorProbe.probe(),
      "proximity": ProximityProbe.probe(),
      "multiTouch": MultiTouchProbe.probe(),
      "battery": BatteryProbe.probe(),
      "storage": StorageProbe.probe(),
      "inputPeripherals": InputPeripheralsProbe.probe(),
      "platformChannels": PlatformChannelsProbe.probe(),
      "ffi": FfiProbe.probe(),
      "platformViews": PlatformViewsProbe.probe(),
      "temperature": TemperatureProbe.probe(),
    ]
  }
}
