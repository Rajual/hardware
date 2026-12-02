import 'package:equatable/equatable.dart';

/// Directorio de destino del archivo (Req. 10.4).
enum StorageLocation { documents, temporary }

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
