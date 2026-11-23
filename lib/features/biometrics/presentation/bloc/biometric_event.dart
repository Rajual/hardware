import 'package:equatable/equatable.dart';

/// Eventos inmutables de la demo de biometría.
sealed class BiometricEvent extends Equatable {
  const BiometricEvent();

  @override
  List<Object?> get props => [];
}

/// Consulta el soporte y los tipos de biometría inscritos.
final class BiometricStarted extends BiometricEvent {
  const BiometricStarted();
}

/// Solicita autenticación. Con [biometricOnly] en `false` se permite el
/// PIN, patrón o contraseña del dispositivo como alternativa.
final class BiometricAuthRequested extends BiometricEvent {
  const BiometricAuthRequested({this.biometricOnly = true});

  final bool biometricOnly;

  @override
  List<Object?> get props => [biometricOnly];
}
