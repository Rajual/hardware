import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../domain/rules/validators.dart';
import '../../../../domain/services/storage_service.dart';

/// Directorio de destino del archivo (Req. 10.4).
enum StorageLocation { documents, temporary }

/// Nombre del archivo de la demo.
const String kStorageFileName = 'demo_storage.demo.txt';

const int kStorageMinLength = 1;
const int kStorageMaxLength = 1000;

const String kStorageLimitMessage =
    'El texto debe tener entre 1 y 1000 caracteres.';
const String kStorageSavedMessage = 'Archivo guardado correctamente.';
const String kStorageNothingSavedMessage = 'No hay contenido guardado.';

sealed class StorageEvent extends Equatable {
  const StorageEvent();

  @override
  List<Object?> get props => [];
}

final class StorageLocationChanged extends StorageEvent {
  const StorageLocationChanged(this.location);

  final StorageLocation location;

  @override
  List<Object?> get props => [location];
}

final class StorageSaveRequested extends StorageEvent {
  const StorageSaveRequested(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

final class StorageReadRequested extends StorageEvent {
  const StorageReadRequested();
}

class StorageState extends Equatable {
  const StorageState({
    this.location = StorageLocation.documents,
    this.busy = false,
    this.message,
    this.isError = false,
    this.content,
  });

  final StorageLocation location;
  final bool busy;
  final String? message;
  final bool isError;

  /// Contenido leído (Req. 10.7); `null` si no se ha leído o no existe.
  final String? content;

  StorageState copyWith({
    StorageLocation? location,
    bool? busy,
    String? message,
    bool? isError,
    String? content,
    bool clearMessage = false,
    bool clearContent = false,
  }) => StorageState(
    location: location ?? this.location,
    busy: busy ?? this.busy,
    message: clearMessage ? null : (message ?? this.message),
    isError: isError ?? this.isError,
    content: clearContent ? null : (content ?? this.content),
  );

  @override
  List<Object?> get props => [location, busy, message, isError, content];
}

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
