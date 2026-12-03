import LocalAuthentication

enum BiometricsProbe {
  static func probe() -> [String: Any?] {
    let context = LAContext()
    var error: NSError?
    let canEval = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    if canEval {
      let kind = context.biometryType == .faceID ? "Face ID" : (context.biometryType == .touchID ? "Touch ID" : "Biometría")
      return ["present": true, "info": "\(kind) disponible", "reason": nil]
    }
    if let err = error, err.code == LAError.biometryNotEnrolled.rawValue {
      return ["present": true, "info": "Hardware biométrico presente · Sin biometría inscrita", "reason": nil]
    }
    if let err = error, err.code == LAError.biometryLockout.rawValue {
      return ["present": true, "info": "Biometría bloqueada temporalmente · Requiere código", "reason": nil]
    }
    return ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con Face ID ni Touch ID."]
  }
}
