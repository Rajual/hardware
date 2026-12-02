import 'package:hardware/core/foundation/hardware_failure.dart';

enum CameraLens { back, front }

/// Modos de flash/linterna (Req. 6.7).
enum CameraFlash { off, auto, on }

/// Referencia a un archivo capturado (ruta interna de la app).
class CapturedMedia {
  const CapturedMedia({required this.path, required this.isVideo});
  final String path;
  final bool isVideo;
}

abstract interface class CameraService {
  Future<Result<List<CameraLens>>> availableLenses();
  Future<Result<void>> initialize(CameraLens lens);
  Future<Result<CapturedMedia>> takePhoto();
  Future<Result<void>> startVideo();
  Future<Result<CapturedMedia>> stopVideo();
  Future<Result<void>> switchLens();
  Future<Result<({double min, double max})>> zoomRange();
  Future<Result<void>> setZoom(double zoom);

  /// Modos de flash que soporta la cámara activa (Req. 6.7).
  Future<Result<List<CameraFlash>>> supportedFlashModes();
  Future<Result<void>> setFlash(CameraFlash mode);

  /// Alternativa con `image_picker` (Req. 6.9). `CancelledFailure` si el
  /// usuario no elige archivo.
  Future<Result<CapturedMedia>> pickFromGallery();
  Future<Result<void>> dispose();
}
