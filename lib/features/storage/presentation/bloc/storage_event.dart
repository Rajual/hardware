import 'package:equatable/equatable.dart';

import 'storage_state.dart';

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
