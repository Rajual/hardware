import 'package:flutter/material.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';
import 'package:hardware/features/camera/domain/camera_service.dart';
import 'package:image_picker/image_picker.dart';

/// Doble de prueba para la demo de cámara (no se usa en producción).
///
/// Simulación de cámara para plataformas sin vista previa. Con [picker] la
/// alternativa de `image_picker` selecciona archivos reales (Req. 6.9).
class MockCameraService implements CameraService {
  MockCameraService({this.picker, this.failure});

  final ImagePicker? picker;

  /// Si no es nulo, `initialize` devuelve este fallo (útil para pruebas).
  HardwareFailure? failure;

  CameraLens _lens = CameraLens.back;
  bool _initialized = false;
  bool _recording = false;
  double zoom = 1;
  CameraFlash flash = CameraFlash.off;
  int _counter = 0;

  /// Vista previa simulada.
  Widget buildPreview(BuildContext context) => ColoredBox(
    color: Colors.black87,
    child: Center(
      child: Text(
        _lens == CameraLens.back
            ? 'Vista previa simulada (trasera)'
            : 'Vista previa simulada (frontal)',
        style: const TextStyle(color: Colors.white, fontSize: 18),
      ),
    ),
  );

  @override
  Future<Result<List<CameraLens>>> availableLenses() async =>
      right(const [CameraLens.back, CameraLens.front]);

  @override
  Future<Result<void>> initialize(CameraLens lens) async {
    final f = failure;
    if (f != null) return left(f);
    _lens = lens;
    _initialized = true;
    return right(null);
  }

  Result<void>? _requireInit() => _initialized
      ? null
      : left(const UnsupportedFailure('La cámara no está inicializada'));

  @override
  Future<Result<CapturedMedia>> takePhoto() async {
    if (!_initialized) {
      return left(const UnsupportedFailure('La cámara no está inicializada'));
    }
    return right(
      CapturedMedia(path: 'simulado/foto_${++_counter}.jpg', isVideo: false),
    );
  }

  @override
  Future<Result<void>> startVideo() async {
    final err = _requireInit();
    if (err != null) return err;
    _recording = true;
    return right(null);
  }

  @override
  Future<Result<CapturedMedia>> stopVideo() async {
    if (!_recording) {
      return left(const UnsupportedFailure('No hay grabación en curso'));
    }
    _recording = false;
    return right(
      CapturedMedia(path: 'simulado/video_${++_counter}.mp4', isVideo: true),
    );
  }

  @override
  Future<Result<void>> switchLens() async {
    final err = _requireInit();
    if (err != null) return err;
    _lens = _lens == CameraLens.back ? CameraLens.front : CameraLens.back;
    return right(null);
  }

  @override
  Future<Result<({double min, double max})>> zoomRange() async =>
      right((min: 1.0, max: 4.0));

  @override
  Future<Result<void>> setZoom(double value) async {
    zoom = value;
    return right(null);
  }

  @override
  Future<Result<List<CameraFlash>>> supportedFlashModes() async => right(
    _lens == CameraLens.front
        ? const [CameraFlash.off]
        : const [CameraFlash.off, CameraFlash.auto, CameraFlash.on],
  );

  @override
  Future<Result<void>> setFlash(CameraFlash mode) async {
    flash = mode;
    return right(null);
  }

  @override
  Future<Result<CapturedMedia>> pickFromGallery() async {
    final p = picker;
    if (p == null) {
      return right(
        CapturedMedia(
          path: 'simulado/imagen_${++_counter}.jpg',
          isVideo: false,
        ),
      );
    }
    return guard(() async {
      final file = await p.pickImage(source: ImageSource.gallery);
      if (file == null) {
        throw const CancelledFailure('No se seleccionó ningún archivo');
      }
      return CapturedMedia(path: file.path, isVideo: false);
    });
  }

  @override
  Future<Result<void>> dispose() async {
    _recording = false;
    _initialized = false;
    return right(null);
  }
}
