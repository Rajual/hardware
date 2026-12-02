import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Calcula disponibilidad y permiso de las 21 tarjetas.
final class HomeStarted extends HomeEvent {
  const HomeStarted();
}

/// Vuelve a consultar (al regresar de una demo o de los ajustes).
final class HomeRefreshRequested extends HomeEvent {
  const HomeRefreshRequested();
}
