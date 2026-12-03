import UIKit

enum CameraProbe {
  static func probe() -> [String: Any?] {
    UIImagePickerController.isSourceTypeAvailable(.camera)
      ? ["present": true, "info": "Cámara iOS detectada", "reason": nil]
      : ["present": false, "info": nil, "reason": "No se detectaron cámaras físicas en este dispositivo."]
  }
}
