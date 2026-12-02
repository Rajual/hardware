import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/haptics/domain/haptics_service.dart';

/// Doble de prueba para la demo de háptica (no se usa en producción):
/// registra las llamadas sin tocar el hardware.
class MockHapticsService implements HapticsService {
  MockHapticsService({this.vibratorAvailable = true});

  final bool vibratorAvailable;

  /// Historial de llamadas, útil para pruebas.
  final List<String> calls = <String>[];

  @override
  Future<Result<bool>> hasVibrator() async => right(vibratorAvailable);

  @override
  Future<Result<void>> vibrate(HapticPattern pattern) async {
    calls.add('vibrate:${pattern.name}');
    return right(null);
  }

  @override
  Future<Result<void>> feedback(HapticFeedbackKind kind) async {
    calls.add('feedback:${kind.name}');
    return right(null);
  }

  @override
  Future<Result<void>> vibrateFor(int milliseconds) async {
    if (!vibratorAvailable) {
      return left(const UnsupportedFailure('Háptica no disponible'));
    }
    calls.add('vibrateFor:${clampHapticDuration(milliseconds)}');
    return right(null);
  }

  @override
  Future<Result<void>> vibratePattern(List<int> segmentsMs) async {
    if (!vibratorAvailable) {
      return left(const UnsupportedFailure('Háptica no disponible'));
    }
    calls.add('vibratePattern:${normalizeHapticPattern(segmentsMs).join(',')}');
    return right(null);
  }

  @override
  Future<Result<void>> cancel() async {
    calls.add('cancel');
    return right(null);
  }
}
