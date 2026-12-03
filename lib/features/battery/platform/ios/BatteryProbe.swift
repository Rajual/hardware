enum BatteryProbe {
  static func probe() -> [String: Any?] {
    #if targetEnvironment(simulator)
      return ["present": false, "info": nil, "reason": "El simulador no cuenta con batería física."]
    #else
      return ["present": true, "info": "Batería física detectada", "reason": nil]
    #endif
  }
}
