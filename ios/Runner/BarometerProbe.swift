import CoreMotion

enum BarometerProbe {
  static func probe() -> [String: Any?] {
    let ok = CMAltimeter.isRelativeAltitudeAvailable()
    return ok
      ? ["present": true, "info": "CoreMotion Altimeter (Barómetro)", "reason": nil]
      : ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con sensor barométrico (presión)."]
  }
}
