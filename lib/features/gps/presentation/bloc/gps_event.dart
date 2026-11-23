import 'package:equatable/equatable.dart';

import 'package:hardware/features/gps/domain/accuracy_level.dart';

sealed class GpsEvent extends Equatable {
  const GpsEvent();

  @override
  List<Object?> get props => [];
}

/// Consulta el estado del servicio de ubicación.
final class GpsStarted extends GpsEvent {
  const GpsStarted();
}

/// Solicita una posición puntual (máximo 15 s en el servicio).
final class GpsPositionRequested extends GpsEvent {
  const GpsPositionRequested();
}

final class GpsAccuracyChanged extends GpsEvent {
  const GpsAccuracyChanged(this.accuracy);

  final AccuracyLevel accuracy;

  @override
  List<Object?> get props => [accuracy];
}

final class GpsTrackingToggled extends GpsEvent {
  const GpsTrackingToggled({required this.enabled});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class GpsDistanceFilterChanged extends GpsEvent {
  const GpsDistanceFilterChanged(this.meters);

  final int meters;

  @override
  List<Object?> get props => [meters];
}

final class GpsCoordinatesRevealToggled extends GpsEvent {
  const GpsCoordinatesRevealToggled();
}

/// Respuesta del usuario al diálogo de consentimiento de geolocalización IP.
final class GpsIpConsentAnswered extends GpsEvent {
  const GpsIpConsentAnswered({required this.consented});

  final bool consented;

  @override
  List<Object?> get props => [consented];
}

/// Interno: posición recibida del rastreo.
final class GpsTrackUpdated extends GpsEvent {
  const GpsTrackUpdated(this.result);

  final Object result;

  @override
  List<Object?> get props => [result];
}
