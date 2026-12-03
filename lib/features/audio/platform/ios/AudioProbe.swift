import AVFoundation

enum AudioProbe {
  static func probe() -> [String: Any?] {
    AVAudioSession.sharedInstance().isInputAvailable
      ? ["present": true, "info": "Micrófono y salida de audio disponibles", "reason": nil]
      : ["present": false, "info": nil, "reason": "Este dispositivo no cuenta con entrada de micrófono."]
  }
}
