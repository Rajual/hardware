enum LightSensorProbe {
  static func probe() -> [String: Any?] {
    ["present": false, "info": nil, "reason": "iOS no expone una API pública para el sensor de luz ambiental."]
  }
}
