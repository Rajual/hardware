# Feature: Near Field Communication (NFC)

Módulo autónomo para lectura y escritura de etiquetas NFC en formato NDEF (hasta 500 caracteres), detección de tecnología subyacente y manejo de estados activado/desactivado/no soportado.

## Contenido

- `domain/`: Interfaces `NfcService`, entidades `NfcTagData`.
- `data/`: `RealNfcService` sobre `nfc_manager`.
- `presentation/`: `NfcBloc`, `NfcView` y cadenas en español.
- `theory/`: Conceptos teóricos sobre intercambio NDEF y sesiones NFC.
- `platform/`: Fragmentos para Android (`android.permission.NFC`) e iOS (`NFCReaderUsageDescription`).
