import 'package:flutter/services.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';
import 'package:vibration/vibration.dart';

import '../domain/haptics_service.dart';

/// Háptica real con `HapticFeedback` y el paquete `vibration` (Req. 9.7-9.9).
class RealHapticsService implements HapticsService {
  @override
  Future<Result<bool>> hasVibrator() => guard(() async {
    // En iOS la háptica del sistema funciona aunque `vibration` no informe.
    return await Vibration.hasVibrator();
  });

  @override
  Future<Result<void>> vibrate(HapticPattern pattern) => guard(() async {
    switch (pattern) {
      case HapticPattern.light:
        await HapticFeedback.lightImpact();
      case HapticPattern.medium:
        await HapticFeedback.mediumImpact();
      case HapticPattern.heavy:
      case HapticPattern.error:
        await HapticFeedback.heavyImpact();
      case HapticPattern.success:
        await HapticFeedback.selectionClick();
    }
  });

  @override
  Future<Result<void>> feedback(HapticFeedbackKind kind) => guard(() async {
    switch (kind) {
      case HapticFeedbackKind.vibrate:
        await HapticFeedback.vibrate();
      case HapticFeedbackKind.mediumImpact:
        await HapticFeedback.mediumImpact();
      case HapticFeedbackKind.selectionClick:
        await HapticFeedback.selectionClick();
    }
  });

  @override
  Future<Result<void>> vibrateFor(int milliseconds) => guard(() async {
    await _ensureVibrator();
    await Vibration.vibrate(duration: clampHapticDuration(milliseconds));
  });

  @override
  Future<Result<void>> vibratePattern(List<int> segmentsMs) => guard(() async {
    await _ensureVibrator();
    final pattern = normalizeHapticPattern(segmentsMs);
    if (pattern.isEmpty) return;
    await Vibration.vibrate(pattern: pattern);
  });

  @override
  Future<Result<void>> cancel() => guard(Vibration.cancel);

  Future<void> _ensureVibrator() async {
    if (!await Vibration.hasVibrator()) {
      throw const UnsupportedFailure('Háptica no disponible');
    }
  }
}
