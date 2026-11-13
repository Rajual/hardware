import 'package:equatable/equatable.dart';

import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/services/camera_service.dart';

enum CameraStatus { loading, ready, failure }

/// Estado inmutable de la demo de cámara.
final class CameraState extends Equatable {
  const CameraState({
    this.status = CameraStatus.loading,
    this.lens = CameraLens.back,
    this.canSwitch = false,
    this.flash = CameraFlash.off,
    this.flashModes = const [CameraFlash.off],
    this.zoom = 1,
    this.zoomMin = 1,
    this.zoomMax = 1,
    this.recording = false,
    this.elapsed = Duration.zero,
    this.photo,
    this.video,
    this.picked,
    this.limitReached = false,
    this.failure,
  });

  final CameraStatus status;
  final CameraLens lens;
  final bool canSwitch;
  final CameraFlash flash;
  final List<CameraFlash> flashModes;
  final double zoom;
  final double zoomMin;
  final double zoomMax;
  final bool recording;

  /// Tiempo transcurrido de grabación (Req. 6.4).
  final Duration elapsed;
  final CapturedMedia? photo;
  final CapturedMedia? video;
  final CapturedMedia? picked;

  /// Aviso de límite de 60 s alcanzado (Req. 6.6).
  final bool limitReached;

  /// Último fallo; los archivos ya guardados se conservan (Req. 6.11).
  final HardwareFailure? failure;

  CameraState copyWith({
    CameraStatus? status,
    CameraLens? lens,
    bool? canSwitch,
    CameraFlash? flash,
    List<CameraFlash>? flashModes,
    double? zoom,
    double? zoomMin,
    double? zoomMax,
    bool? recording,
    Duration? elapsed,
    CapturedMedia? photo,
    CapturedMedia? video,
    CapturedMedia? picked,
    bool? limitReached,
    HardwareFailure? failure,
    bool clearFailure = false,
  }) => CameraState(
    status: status ?? this.status,
    lens: lens ?? this.lens,
    canSwitch: canSwitch ?? this.canSwitch,
    flash: flash ?? this.flash,
    flashModes: flashModes ?? this.flashModes,
    zoom: zoom ?? this.zoom,
    zoomMin: zoomMin ?? this.zoomMin,
    zoomMax: zoomMax ?? this.zoomMax,
    recording: recording ?? this.recording,
    elapsed: elapsed ?? this.elapsed,
    photo: photo ?? this.photo,
    video: video ?? this.video,
    picked: picked ?? this.picked,
    limitReached: limitReached ?? this.limitReached,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [
    status,
    lens,
    canSwitch,
    flash,
    flashModes,
    zoom,
    zoomMin,
    zoomMax,
    recording,
    elapsed,
    photo?.path,
    video?.path,
    picked?.path,
    limitReached,
    failure,
  ];
}
