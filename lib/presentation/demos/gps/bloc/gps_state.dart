import 'package:equatable/equatable.dart';

import '../../../../domain/entities/accuracy_level.dart';
import '../../../../domain/entities/geo_position.dart';
import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/services/gps_service.dart';

class GpsState extends Equatable {
  const GpsState({
    this.serviceStatus,
    this.position,
    this.accuracy = AccuracyLevel.medium,
    this.distanceFilterMeters = 10,
    this.tracking = false,
    this.loading = false,
    this.coordinatesVisible = false,
    this.ipConsentRequired = false,
    this.failure,
  });

  final LocationServiceStatus? serviceStatus;

  /// Última posición conocida; se conserva ante fallos.
  final GeoPosition? position;
  final AccuracyLevel accuracy;
  final int distanceFilterMeters;
  final bool tracking;
  final bool loading;

  /// Oculto por defecto (Requisito 5.12).
  final bool coordinatesVisible;

  /// `true` cuando la UI debe mostrar el diálogo de consentimiento IP.
  final bool ipConsentRequired;
  final HardwareFailure? failure;

  bool get isApproximate => position?.source == PositionSource.ip;

  GpsState copyWith({
    LocationServiceStatus? serviceStatus,
    GeoPosition? position,
    AccuracyLevel? accuracy,
    int? distanceFilterMeters,
    bool? tracking,
    bool? loading,
    bool? coordinatesVisible,
    bool? ipConsentRequired,
    HardwareFailure? failure,
    bool clearFailure = false,
  }) => GpsState(
    serviceStatus: serviceStatus ?? this.serviceStatus,
    position: position ?? this.position,
    accuracy: accuracy ?? this.accuracy,
    distanceFilterMeters: distanceFilterMeters ?? this.distanceFilterMeters,
    tracking: tracking ?? this.tracking,
    loading: loading ?? this.loading,
    coordinatesVisible: coordinatesVisible ?? this.coordinatesVisible,
    ipConsentRequired: ipConsentRequired ?? this.ipConsentRequired,
    failure: clearFailure ? null : (failure ?? this.failure),
  );

  @override
  List<Object?> get props => [
    serviceStatus,
    position,
    accuracy,
    distanceFilterMeters,
    tracking,
    loading,
    coordinatesVisible,
    ipConsentRequired,
    failure,
  ];
}
