import CoreHaptics

enum HapticsProbe {
  static func probe() -> [String: Any?] {
    #if targetEnvironment(simulator)
      let isSimulator = true
    #else
      let isSimulator = false
    #endif
    let ok = CHHapticEngine.capabilitiesForHardware().supportsHaptics || !isSimulator
    return ok
      ? ["present": true, "info": "Taptic Engine disponible", "reason": nil]
      : ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con motor háptico."]
  }
}
