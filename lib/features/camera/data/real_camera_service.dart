import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/camera_service.dart';

/// Implementación sobre `camera` e `image_picker`. Nunca propaga excepciones.
class RealCameraService implements CameraService {
  RealCameraService({
    ImagePicker? picker,
    Future<List<CameraDescription>> Function()? camerasProvider,
  }) : _picker = picker ?? ImagePicker(),
       _camerasProvider = camerasProvider ?? availableCameras;

  final ImagePicker _picker;
  final Future<List<CameraDescription>> Function() _camerasProvider;

  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  CameraLens _lens = CameraLens.back;

  /// Vista previa de la cámara activa (vacía si no hay controlador).
  Widget buildPreview(BuildContext context) {
    final c = _controller;
    if (c == null || !c.value.isInitialized) return const SizedBox.shrink();
    return CameraPreview(c);
  }

  Future<Result<T>> _run<T>(Future<T> Function() body) async {
    try {
      return right(await body());
    } on CameraException catch (e) {
      return left(_mapCameraException(e));
    } on Object catch (e) {
      return left(mapExceptionToFailure(e));
    }
  }

  HardwareFailure _mapCameraException(CameraException e) {
    final code = e.code.toLowerCase();
    if (code.contains('accessdenied') || code.contains('permission')) {
      return const PermissionFailure('Permiso de cámara denegado');
    }
    if (code.contains('inuse') || code.contains('busy')) {
      return const DeviceBusyFailure('La cámara está en uso');
    }
    return UnknownFailure('Error de cámara: ${e.code}');
  }

  CameraLens _toLens(CameraLensDirection d) =>
      d == CameraLensDirection.front ? CameraLens.front : CameraLens.back;

  Future<List<CameraDescription>> _loadCameras() async {
    if (_cameras.isEmpty) _cameras = await _camerasProvider();
    return _cameras;
  }

  @override
  Future<Result<List<CameraLens>>> availableLenses() => _run(() async {
    final cams = await _loadCameras();
    return cams.map((c) => _toLens(c.lensDirection)).toSet().toList();
  });

  @override
  Future<Result<void>> initialize(CameraLens lens) => _run(() async {
    await _release();
    final cams = await _loadCameras();
    final match = cams.where((c) => _toLens(c.lensDirection) == lens);
    if (cams.isEmpty) {
      throw const UnsupportedFailure('No hay cámaras disponibles');
    }
    final description = match.isNotEmpty ? match.first : cams.first;
    final controller = CameraController(
      description,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    _controller = controller;
    await controller.initialize().timeout(const Duration(seconds: 10));
    _lens = _toLens(description.lensDirection);
  });

  CameraController _active() {
    final c = _controller;
    if (c == null || !c.value.isInitialized) {
      throw const UnsupportedFailure('La cámara no está inicializada');
    }
    return c;
  }

  @override
  Future<Result<CapturedMedia>> takePhoto() => _run(() async {
    final file = await _active().takePicture();
    return CapturedMedia(path: file.path, isVideo: false);
  });

  @override
  Future<Result<void>> startVideo() =>
      _run(() => _active().startVideoRecording());

  @override
  Future<Result<CapturedMedia>> stopVideo() => _run(() async {
    final file = await _active().stopVideoRecording();
    return CapturedMedia(path: file.path, isVideo: true);
  });

  @override
  Future<Result<void>> switchLens() async {
    final lenses = await availableLenses();
    return switch (lenses) {
      Left(:final value) => left(value),
      Right(:final value) when value.length < 2 => left(
        const UnsupportedFailure('Solo hay una cámara disponible'),
      ),
      Right() => initialize(
        _lens == CameraLens.back ? CameraLens.front : CameraLens.back,
      ),
    };
  }

  @override
  Future<Result<({double min, double max})>> zoomRange() => _run(() async {
    final c = _active();
    final min = await c.getMinZoomLevel();
    final max = await c.getMaxZoomLevel();
    return (min: min, max: max);
  });

  @override
  Future<Result<void>> setZoom(double zoom) =>
      _run(() => _active().setZoomLevel(zoom));

  @override
  Future<Result<List<CameraFlash>>> supportedFlashModes() => _run(() async {
    _active();
    // La cámara frontal normalmente no tiene flash.
    return _lens == CameraLens.front
        ? [CameraFlash.off]
        : [CameraFlash.off, CameraFlash.auto, CameraFlash.on];
  });

  @override
  Future<Result<void>> setFlash(CameraFlash mode) => _run(
    () => _active().setFlashMode(switch (mode) {
      CameraFlash.off => FlashMode.off,
      CameraFlash.auto => FlashMode.auto,
      CameraFlash.on => FlashMode.always,
    }),
  );

  @override
  Future<Result<CapturedMedia>> pickFromGallery() => _run(() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) {
      throw const CancelledFailure('No se seleccionó ningún archivo');
    }
    return CapturedMedia(path: file.path, isVideo: false);
  });

  Future<void> _release() async {
    final c = _controller;
    _controller = null;
    if (c == null) return;
    try {
      if (c.value.isRecordingVideo) await c.stopVideoRecording();
    } on Object catch (_) {}
    await c.dispose();
  }

  @override
  Future<Result<void>> dispose() => _run(_release);
}
