import CoreLocation

enum GpsProbe {
  static func probe() -> [String: Any?] {
    #if targetEnvironment(simulator)
      let isSimulator = true
    #else
      let isSimulator = false
    #endif
    let ok = CLLocationManager.headingAvailable() ||
      CLLocationManager.significantLocationChangeMonitoringAvailable() || !isSimulator
    return ok
      ? [
          "present": true,
          "info": CLLocationManager.locationServicesEnabled()
            ? "CoreLocation GPS activo"
            : "Hardware GPS presente · Ubicación desactivada",
          "reason": nil,
        ]
      : ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con receptor GPS."]
  }
}
