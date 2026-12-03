import CoreMotion

enum AccelerometerProbe {
  static func probe() -> [String: Any?] {
    let ok = CMMotionManager().isAccelerometerAvailable
    return ok
      ? ["present": true, "info": "CoreMotion Accelerometer", "reason": nil]
      : ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con acelerómetro físico."]
  }
}
