import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/entities/biometric_capability.dart';
import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/services/biometric_service.dart';
import 'biometric_event.dart';
import 'biometric_state.dart';

export 'biometric_event.dart';
export 'biometric_state.dart';

/// Orquesta la demo de biometría. Solo conoce el [BiometricService] de
/// dominio y expone únicamente un booleano o un fallo tipado.
class BiometricBloc extends Bloc<BiometricEvent, BiometricState> {
  BiometricBloc({required BiometricService service})
    : _service = service,
      super(const BiometricLoading()) {
    on<BiometricStarted>(_onStarted);
    on<BiometricAuthRequested>(_onAuthRequested);
  }

  /// Motivo mostrado por el sistema (1 a 100 caracteres).
  static const authReason = 'Confirma tu identidad para la demostración';

  final BiometricService _service;
  BiometricCapability? _capability;

  Future<void> _onStarted(
    BiometricStarted event,
    Emitter<BiometricState> emit,
  ) async {
    emit(const BiometricLoading());
    final result = await _service.queryCapability();
    result.fold((failure) => emit(BiometricFailureState(failure)), (
      capability,
    ) {
      _capability = capability;
      emit(BiometricReady(capability));
    });
  }

  Future<void> _onAuthRequested(
    BiometricAuthRequested event,
    Emitter<BiometricState> emit,
  ) async {
    if (state is BiometricAuthenticating) return;
    emit(const BiometricAuthenticating());
    final result = await _service.authenticate(
      reason: authReason,
      biometricOnly: event.biometricOnly,
    );
    result.fold(
      (failure) => emit(_stateForFailure(failure)),
      (ok) => emit(
        ok
            ? const BiometricResult(success: true)
            : const BiometricResult(
                success: false,
                message: 'Autenticación fallida.',
              ),
      ),
    );
  }

  BiometricState _stateForFailure(HardwareFailure failure) {
    final capability = _capability;
    return switch (failure) {
      // Bloqueo: la demo sigue abierta con el botón biométrico deshabilitado.
      LockedOutFailure() when capability != null => BiometricReady(
        capability,
        lockout: failure,
      ),
      // Cancelación o tiempo agotado: resultado de fallo, reintento posible.
      CancelledFailure() => BiometricResult(
        success: false,
        message: failure.message.isEmpty
            ? 'Autenticación cancelada.'
            : failure.message,
      ),
      TimeoutFailure() => BiometricResult(
        success: false,
        message: failure.message.isEmpty ? 'Tiempo agotado.' : failure.message,
      ),
      _ => BiometricFailureState(failure),
    };
  }
}
