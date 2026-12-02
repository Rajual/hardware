import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/sensor/sensor_display.dart';
import '../../domain/camera_rules.dart';
import '../../domain/camera_service.dart';
import 'camera_event.dart';
import 'camera_state.dart';

export 'camera_event.dart';
export 'camera_state.dart';

/// Orquesta la demo de cámara (Req. 6.1–6.12). Al cerrarse detiene la
/// grabación en curso y libera el controlador (Req. 6.12).
class CameraBloc extends Bloc<CameraEvent, CameraState> {
  CameraBloc({
    required CameraService service,
    this.recordingLimit = const Duration(seconds: 60),
  }) : _service = service,
       super(const CameraState()) {
    on<CameraStarted>(_onStarted);
    on<CameraSwitchRequested>(_onSwitch);
    on<CameraPhotoRequested>(_onPhoto);
    on<CameraVideoToggled>(_onVideoToggled);
    on<CameraFlashChanged>(_onFlash);
    on<CameraZoomChanged>(_onZoom);
    on<CameraPickRequested>(_onPick);
    on<CameraTicked>(_onTicked);
  }

  final CameraService _service;

  /// Límite de grabación (60 s por requisito).
  final Duration recordingLimit;
  Timer? _timer;

  Future<void> _onStarted(
    CameraStarted event,
    Emitter<CameraState> emit,
  ) async {
    emit(const CameraState());
    final lenses = await _service.availableLenses();
    final init = await _service.initialize(CameraLens.back);
    if (init.isLeft()) {
      emit(
        state.copyWith(
          status: CameraStatus.failure,
          failure: init.swap().toNullable(),
        ),
      );
      return;
    }
    await _refreshCapabilities(
      emit,
      lens: CameraLens.back,
      canSwitch: lenses.fold((_) => false, (l) => l.length > 1),
    );
  }

  Future<void> _refreshCapabilities(
    Emitter<CameraState> emit, {
    required CameraLens lens,
    bool? canSwitch,
  }) async {
    final flashModes = (await _service.supportedFlashModes()).getOrElse(
      (_) => const [CameraFlash.off],
    );
    final range = (await _service.zoomRange()).getOrElse(
      (_) => (min: 1.0, max: 1.0),
    );
    emit(
      state.copyWith(
        status: CameraStatus.ready,
        lens: lens,
        canSwitch: canSwitch,
        flash: CameraFlash.off,
        flashModes: flashModes,
        zoom: range.min,
        zoomMin: range.min,
        zoomMax: range.max,
        clearFailure: true,
      ),
    );
  }

  Future<void> _onSwitch(
    CameraSwitchRequested event,
    Emitter<CameraState> emit,
  ) async {
    if (state.status != CameraStatus.ready || state.recording) return;
    final result = await _service.switchLens();
    if (result.isLeft()) {
      emit(state.copyWith(failure: result.swap().toNullable()));
      return;
    }
    await _refreshCapabilities(
      emit,
      lens: state.lens == CameraLens.back ? CameraLens.front : CameraLens.back,
    );
  }

  Future<void> _onPhoto(
    CameraPhotoRequested event,
    Emitter<CameraState> emit,
  ) async {
    if (state.status != CameraStatus.ready || state.recording) return;
    final result = await _service.takePhoto();
    result.fold(
      (f) => emit(state.copyWith(failure: f)),
      (media) => emit(state.copyWith(photo: media, clearFailure: true)),
    );
  }

  Future<void> _onVideoToggled(
    CameraVideoToggled event,
    Emitter<CameraState> emit,
  ) async {
    if (state.status != CameraStatus.ready) return;
    if (state.recording) {
      await _stopRecording(emit, limitReached: false);
      return;
    }
    final result = await _service.startVideo();
    result.fold((f) => emit(state.copyWith(failure: f)), (_) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!isClosed) add(const CameraTicked());
      });
      emit(
        state.copyWith(
          recording: true,
          elapsed: Duration.zero,
          limitReached: false,
          clearFailure: true,
        ),
      );
    });
  }

  Future<void> _onTicked(CameraTicked event, Emitter<CameraState> emit) async {
    if (!state.recording) return;
    final elapsed = state.elapsed + const Duration(seconds: 1);
    emit(state.copyWith(elapsed: elapsed));
    if (shouldStopRecording(elapsed, recordingLimit)) {
      await _stopRecording(emit, limitReached: true);
    }
  }

  Future<void> _stopRecording(
    Emitter<CameraState> emit, {
    required bool limitReached,
  }) async {
    _timer?.cancel();
    _timer = null;
    final result = await _service.stopVideo();
    result.fold(
      (f) => emit(state.copyWith(recording: false, failure: f)),
      (media) => emit(
        state.copyWith(
          recording: false,
          video: media,
          limitReached: limitReached,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _onFlash(
    CameraFlashChanged event,
    Emitter<CameraState> emit,
  ) async {
    if (!state.flashModes.contains(event.mode)) return;
    final result = await _service.setFlash(event.mode);
    result.fold(
      (f) => emit(state.copyWith(failure: f)),
      (_) => emit(state.copyWith(flash: event.mode, clearFailure: true)),
    );
  }

  Future<void> _onZoom(
    CameraZoomChanged event,
    Emitter<CameraState> emit,
  ) async {
    final zoom = clampZoom(event.zoom, state.zoomMin, state.zoomMax);
    final result = await _service.setZoom(zoom);
    result.fold(
      (f) => emit(state.copyWith(failure: f)),
      (_) => emit(state.copyWith(zoom: zoom, clearFailure: true)),
    );
  }

  Future<void> _onPick(
    CameraPickRequested event,
    Emitter<CameraState> emit,
  ) async {
    final result = await _service.pickFromGallery();
    result.fold((f) {
      // Cancelar la selección no es un error.
      if (f is! CancelledFailure) emit(state.copyWith(failure: f));
    }, (media) => emit(state.copyWith(picked: media, clearFailure: true)));
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    _timer = null;
    if (state.recording) await _service.stopVideo();
    await _service.dispose();
    return super.close();
  }
}
