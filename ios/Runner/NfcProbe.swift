import CoreNFC

enum NfcProbe {
  static func probe() -> [String: Any?] {
    NFCNDEFReaderSession.readingAvailable
      ? ["present": true, "info": "CoreNFC NDEF disponible", "reason": nil]
      : ["present": false, "info": nil, "reason": "Este dispositivo no soporta lectura NFC."]
  }
}
