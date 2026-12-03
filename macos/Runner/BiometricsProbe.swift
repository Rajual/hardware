import LocalAuthentication

enum BiometricsProbe {
  static func probe() -> [String: Any?] {
    let laContext = LAContext()
    var authErr: NSError?
    let canBio = laContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &authErr)
    return [
      "outcome": canBio ? "ok" : "noHardware",
      "hardwareInfo": canBio ? "Touch ID / LocalAuthentication" : nil,
      "reason": canBio ? nil : "Touch ID no disponible en este Mac.",
    ]
  }
}
