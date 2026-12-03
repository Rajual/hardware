import CoreMotion

enum MagnetometerProbe {
  static func probe() -> [String: Any?] {
    let ok = CMMotionManager().isMagnetometerAvailable
    return ok
      ? ["present": true, "info": "CoreMotion Magnetometer", "reason": nil]
      : ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con magnetómetro (brújula)."]
  }
}
