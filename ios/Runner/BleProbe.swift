enum BleProbe {
  static func probe() -> [String: Any?] {
    #if targetEnvironment(simulator)
      return ["present": false, "info": nil, "reason": "Bluetooth LE no está disponible en el simulador de iOS."]
    #else
      return ["present": true, "info": "CoreBluetooth BLE disponible", "reason": nil]
    #endif
  }
}
