import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:hardware/core/sensor/sensor_display.dart';
import '../../domain/storage_service.dart';
import 'storage_event.dart';
import 'storage_state.dart';

export 'storage_event.dart';
export 'storage_state.dart';

/// Nombre del archivo de la demo.
const String kStorageFileName = 'demo_storage.demo.txt';

const int kStorageMinLength = 1;
const int kStorageMaxLength = 1000;

const String kStorageLimitMessage =
    'El texto debe tener entre 1 y 1000 caracteres.';
const String kStorageSavedMessage = 'Archivo guardado correctamente.';
const String kStorageNothingSavedMessage = 'No hay contenido guardado.';

/// BLoC de la demo de almacenamiento (Req. 10.4-10.9).
///
/// [serviceFor] resuelve el servicio según el directorio elegido.
class StorageBloc extends Bloc<StorageEvent, StorageState> {
  StorageBloc({required StorageService Function(StorageLocation) serviceFor})
    : _serviceFor = serviceFor,
      super(const StorageState()) {
    on<StorageLocationChanged>(
      (e, emit) => emit(
        state.copyWith(
          location: e.location,
          clearMessage: true,
          clearContent: true,
          isError: false,
        ),
      ),
    );
    on<StorageSaveRequested>(_onSave, transformer: droppable());
    on<StorageReadRequested>(_onRead, transformer: droppable());
  }

  final StorageService Function(StorageLocation) _serviceFor;

  Future<void> _onSave(
    StorageSaveRequested event,
    Emitter<StorageState> emit,
  ) async {
    if (!validateLength(event.text, kStorageMinLength, kStorageMaxLength)) {
      emit(state.copyWith(message: kStorageLimitMessage, isError: true));
      return;
    }
    emit(state.copyWith(busy: true, clearMessage: true));
    final result = await _serviceFor(
      state.location,
    ).write(kStorageFileName, event.text);
    result.fold(
      (f) =>
          emit(state.copyWith(busy: false, message: f.message, isError: true)),
      (_) => emit(
        state.copyWith(
          busy: false,
          message: kStorageSavedMessage,
          isError: false,
        ),
      ),
    );
  }

  Future<void> _onRead(
    StorageReadRequested event,
    Emitter<StorageState> emit,
  ) async {
    emit(state.copyWith(busy: true, clearMessage: true));
    final result = await _serviceFor(state.location).read(kStorageFileName);
    result.fold(
      (f) => emit(
        state.copyWith(
          busy: false,
          clearContent: true,
          isError: true,
          message: f.message == 'No hay contenido guardado'
              ? kStorageNothingSavedMessage
              : f.message,
        ),
      ),
      (content) =>
          emit(state.copyWith(busy: false, content: content, isError: false)),
    );
  }
}
