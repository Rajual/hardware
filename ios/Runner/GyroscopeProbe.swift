import CoreMotion

enum GyroscopeProbe {
  static func probe() -> [String: Any?] {
    let ok = CMMotionManager().isGyroAvailable
    return ok
      ? ["present": true, "info": "CoreMotion Gyroscope", "reason": nil]
      : ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con giroscopio físico."]
  }
}
