import 'package:hardware/core/foundation/hardware_failure.dart';

/// Etiqueta NFC detectada (Req. 8.11).
class NfcTagData {
  const NfcTagData({required this.technology, required this.records});

  /// Tipo de tecnología (p. ej. `NFC-A`, `Ndef`).
  final String technology;

  /// Registros NDEF de texto. Dato sensible: enmascarar en registros.
  final List<String> records;
}

abstract interface class NfcService {
  Future<Result<bool>> isAvailable();

  /// Indica si el NFC está soportado pero desactivado (Req. 8.14).
  Future<Result<bool>> isDisabled();

  /// Lee un mensaje NDEF de texto (espera máxima de 30 s).
  Future<Result<String>> readText({
    Duration timeout = const Duration(seconds: 30),
  });

  /// Lee la etiqueta y devuelve tecnología y registros NDEF.
  Future<Result<NfcTagData>> readTag({
    Duration timeout = const Duration(seconds: 30),
  });

  /// Escribe un mensaje NDEF de texto en la etiqueta detectada (1–500 car.).
  Future<Result<void>> writeText(
    String text, {
    Duration timeout = const Duration(seconds: 30),
  });

  /// Cancela la lectura o escritura en curso.
  Future<Result<void>> cancel();

  /// Cierra la sesión activa liberando el hardware (Req. 8.16).
  Future<void> closeSession();
}
