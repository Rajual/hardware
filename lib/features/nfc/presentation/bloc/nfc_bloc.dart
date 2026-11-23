import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/infra/secure_logger.dart';
import 'package:hardware/core/infra/sensitive_value.dart';
import 'package:hardware/core/sensor_stream/validators.dart';

import '../../domain/nfc_service.dart';

/// Espera máxima de etiqueta (Req. 8.13).
const Duration kNfcSessionTimeout = Duration(seconds: 30);

/// Tiempo máximo para cerrar la sesión al salir (Req. 8.16).
const Duration kNfcCloseBudget = Duration(milliseconds: 450);

sealed class NfcEvent extends Equatable {
  const NfcEvent();
  @override
  List<Object?> get props => const [];
}

final class NfcStarted extends NfcEvent {
  const NfcStarted();
}

final class NfcTextChanged extends NfcEvent {
  const NfcTextChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

final class NfcReadRequested extends NfcEvent {
  const NfcReadRequested();
}

final class NfcWriteRequested extends NfcEvent {
  const NfcWriteRequested();
}

final class NfcCancelRequested extends NfcEvent {
  const NfcCancelRequested();
}

enum NfcActivity { idle, reading, writing }

class NfcState extends Equatable {
  const NfcState({
    this.available,
    this.disabled = false,
    this.activity = NfcActivity.idle,
    this.tag,
    this.text = '',
    this.writeSucceeded = false,
    this.failure,
  });

  /// `null` mientras se consulta.
  final bool? available;
  final bool disabled;
  final NfcActivity activity;
  final NfcTagData? tag;

  /// Texto introducido por el usuario; se conserva ante cualquier fallo.
  final String text;
  final bool writeSucceeded;
  final HardwareFailure? failure;

  bool get busy => activity != NfcActivity.idle;

  NfcState copyWith({
    bool? available,
    bool? disabled,
    NfcActivity? activity,
    NfcTagData? tag,
    bool clearTag = false,
    String? text,
    bool? writeSucceeded,
    HardwareFailure? failure,
    bool clearFailure = false,
  }) => NfcState(
    available: available ?? this.available,
    disabled: disabled ?? this.disabled,
    activity: activity ?? this.activity,
    tag: clearTag ? null : (tag ?? this.tag),
    text: text ?? this.text,
    writeSucceeded: writeSucceeded ?? this.writeSucceeded,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [
    available,
    disabled,
    activity,
    tag?.technology,
    tag?.records,
    text,
    writeSucceeded,
    failure,
  ];
}

/// Demo NFC (Req. 8.11–8.14, 8.16, 8.17).
class NfcBloc extends Bloc<NfcEvent, NfcState> {
  NfcBloc({required NfcService service})
    : _service = service,
      super(const NfcState()) {
    on<NfcStarted>(_onStarted);
    on<NfcTextChanged>(
      (e, emit) => emit(state.copyWith(text: e.text, writeSucceeded: false)),
    );
    on<NfcReadRequested>(_onRead, transformer: droppable());
    on<NfcWriteRequested>(_onWrite, transformer: droppable());
    on<NfcCancelRequested>(_onCancel);
  }

  final NfcService _service;

  Future<void> _onStarted(NfcStarted event, Emitter<NfcState> emit) async {
    final av = await _service.isAvailable();
    final dis = await _service.isDisabled();
    emit(
      state.copyWith(
        available: av.getOrElse((_) => false),
        disabled: dis.getOrElse((_) => false),
        failure: av.fold((f) => f, (_) => null),
      ),
    );
  }

  Future<void> _onRead(NfcReadRequested event, Emitter<NfcState> emit) async {
    emit(
      state.copyWith(
        activity: NfcActivity.reading,
        clearFailure: true,
        clearTag: true,
        writeSucceeded: false,
      ),
    );
    final r = await _service.readTag(timeout: kNfcSessionTimeout);
    r.fold(
      (f) => emit(state.copyWith(activity: NfcActivity.idle, failure: f)),
      (tag) {
        SecureLogger.log(
          'NFC lectura ${tag.technology}: ${tag.records.join(' | ')}',
          values: [for (final rec in tag.records) SensitiveValue(rec)],
          name: 'nfc',
        );
        emit(state.copyWith(activity: NfcActivity.idle, tag: tag));
      },
    );
  }

  Future<void> _onWrite(NfcWriteRequested event, Emitter<NfcState> emit) async {
    final text = state.text;
    if (!validateLength(text, 1, 500)) {
      emit(
        state.copyWith(
          failure: const UnknownFailure('El texto debe tener 1–500 caracteres'),
          writeSucceeded: false,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        activity: NfcActivity.writing,
        clearFailure: true,
        writeSucceeded: false,
      ),
    );
    final r = await _service.writeText(text, timeout: kNfcSessionTimeout);
    SecureLogger.log(
      'NFC escritura (${text.length} caracteres): $text',
      values: [SensitiveValue(text)],
      name: 'nfc',
    );
    // El texto del usuario se conserva en ambos casos (Req. 8.13).
    r.fold(
      (f) => emit(state.copyWith(activity: NfcActivity.idle, failure: f)),
      (_) => emit(
        state.copyWith(activity: NfcActivity.idle, writeSucceeded: true),
      ),
    );
  }

  Future<void> _onCancel(
    NfcCancelRequested event,
    Emitter<NfcState> emit,
  ) async {
    await _service.cancel();
  }

  @override
  Future<void> close() async {
    try {
      await _service.closeSession().timeout(kNfcCloseBudget);
    } on Object {
      // Cierre best-effort dentro del presupuesto de 500 ms.
    }
    return super.close();
  }
}
