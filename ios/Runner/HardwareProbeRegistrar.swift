import AVFoundation
import CoreHaptics
import CoreLocation
import CoreMotion
import CoreNFC
import Flutter
import LocalAuthentication
import UIKit

/// Sonda nativa de hardware para iOS (`hardware/probes`).
enum HardwareProbeRegistrar {
  static let channelName = "hardware/probes"

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { call, result in
      if call.method == "probeAll" {
        result(probeAll())
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func probeAll() -> [String: [String: Any?]] {
    let motion = CMMotionManager()
    #if targetEnvironment(simulator)
      let isSimulator = true
    #else
      let isSimulator = false
    #endif

    return [
      "biometrics": probeBiometrics(),
      "accelerometer": motion.isAccelerometerAvailable
        ? entry(present: true, info: "CoreMotion Accelerometer")
        : entry(present: false, reason: "Este dispositivo no cuenta con acelerómetro físico."),
      "gps": CLLocationManager.headingAvailable() || CLLocationManager.significantLocationChangeMonitoringAvailable() || !isSimulator
        ? entry(
            present: true,
            info: CLLocationManager.locationServicesEnabled()
              ? "CoreLocation GPS activo"
              : "Hardware GPS presente · Ubicación desactivada"
          )
        : entry(present: false, reason: "Este dispositivo no cuenta con receptor GPS."),
      "camera": UIImagePickerController.isSourceTypeAvailable(.camera)
        ? entry(present: true, info: "Cámara iOS detectada")
        : entry(present: false, reason: "No se detectaron cámaras físicas en este dispositivo."),
      "gyroscope": motion.isGyroAvailable
        ? entry(present: true, info: "CoreMotion Gyroscope")
        : entry(present: false, reason: "Este dispositivo no cuenta con giroscopio físico."),
      "magnetometer": motion.isMagnetometerAvailable
        ? entry(present: true, info: "CoreMotion Magnetometer")
        : entry(present: false, reason: "Este dispositivo no cuenta con magnetómetro (brújula)."),
      "barometer": CMAltimeter.isRelativeAltitudeAvailable()
        ? entry(present: true, info: "CoreMotion Altimeter (Barómetro)")
        : entry(present: false, reason: "Este dispositivo no cuenta con sensor barométrico (presión)."),
      "connectivity": entry(present: true, info: "Adaptador de red iOS"),
      "ble": !isSimulator
        ? entry(present: true, info: "CoreBluetooth BLE disponible")
        : entry(present: false, reason: "Bluetooth LE no está disponible en el simulador de iOS."),
      "nfc": NFCNDEFReaderSession.readingAvailable
        ? entry(present: true, info: "CoreNFC NDEF disponible")
        : entry(present: false, reason: "Este dispositivo no soporta lectura NFC."),
      "audio": AVAudioSession.sharedInstance().isInputAvailable
        ? entry(present: true, info: "Micrófono y salida de audio disponibles")
        : entry(present: false, reason: "Este dispositivo no cuenta con entrada de micrófono."),
      "haptics": CHHapticEngine.capabilitiesForHardware().supportsHaptics || !isSimulator
        ? entry(present: true, info: "Taptic Engine disponible")
        : entry(present: false, reason: "Este dispositivo no cuenta con motor háptico."),
      "lightSensor": entry(
        present: false,
        reason: "iOS no expone una API pública para el sensor de luz ambiental."
      ),
      "proximity": entry(
        present: false,
        reason: "No hay canal nativo de proximidad habilitado en iOS."
      ),
      "multiTouch": entry(present: true, info: "Pantalla Multi-Touch iOS"),
      "battery": !isSimulator
        ? entry(present: true, info: "Batería física detectada")
        : entry(present: false, reason: "El simulador no cuenta con batería física."),
      "storage": entry(present: true, info: "Sandbox de almacenamiento local iOS"),
      "inputPeripherals": entry(present: true, info: "Eventos táctiles y de teclado iOS"),
      "platformChannels": entry(present: true, info: "Canal nativo iOS activo"),
      "ffi": entry(present: true, info: "ABI nativa iOS"),
      "platformViews": entry(present: true, info: "UiKitView registrada"),
    ]
  }

  private static func probeBiometrics() -> [String: Any?] {
    let context = LAContext()
    var error: NSError?
    let canEval = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    if canEval {
      let kind = context.biometryType == .faceID ? "Face ID" : (context.biometryType == .touchID ? "Touch ID" : "Biometría")
      return entry(present: true, info: "\(kind) disponible")
    }
    if let err = error, err.code == LAError.biometryNotEnrolled.rawValue {
      return entry(present: true, info: "Hardware biométrico presente · Sin biometría inscrita")
    }
    return entry(present: false, reason: "Este dispositivo no tiene hardware biométrico disponible.")
  }

  private static func entry(present: Bool, info: String? = nil, reason: String? = nil) -> [String: Any?] {
    return [
      "present": present,
      "info": info,
      "reason": reason,
    ]
  }
}
