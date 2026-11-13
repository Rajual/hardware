import 'package:equatable/equatable.dart';

import '../../../../domain/services/camera_service.dart';

/// Eventos inmutables de la demo de cámara.
sealed class CameraEvent extends Equatable {
  const CameraEvent();
  @override
  List<Object?> get props => [];
}

/// Inicializa la cámara trasera por defecto (también sirve para reintentar).
final class CameraStarted extends CameraEvent {
  const CameraStarted();
}

final class CameraSwitchRequested extends CameraEvent {
  const CameraSwitchRequested();
}

final class CameraPhotoRequested extends CameraEvent {
  const CameraPhotoRequested();
}

/// Inicia o detiene la grabación de video.
final class CameraVideoToggled extends CameraEvent {
  const CameraVideoToggled();
}

final class CameraFlashChanged extends CameraEvent {
  const CameraFlashChanged(this.mode);
  final CameraFlash mode;
  @override
  List<Object?> get props => [mode];
}

final class CameraZoomChanged extends CameraEvent {
  const CameraZoomChanged(this.zoom);
  final double zoom;
  @override
  List<Object?> get props => [zoom];
}

/// Alternativa con `image_picker`.
final class CameraPickRequested extends CameraEvent {
  const CameraPickRequested();
}

/// Tick interno del cronómetro (1 s).
final class CameraTicked extends CameraEvent {
  const CameraTicked();
}
