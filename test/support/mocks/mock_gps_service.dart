import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/gps/domain/accuracy_level.dart';
import 'package:hardware/features/gps/domain/geo_position.dart';
import 'package:hardware/features/gps/domain/gps_service.dart';
import 'package:hardware/features/gps/domain/ip_location_service.dart';

/// Doble de prueba para la demo de GPS (no se usa en producción): las
/// posiciones se emiten con [emit] y los fallos con [emitFailure].
class MockGpsService implements GpsService {
  MockGpsService({
    this.serviceStatus = LocationServiceStatus.enabled,
    this.current,
  });

  LocationServiceStatus serviceStatus;

  /// Respuesta de `currentPosition`; `null` devuelve un fallo de tiempo.
  GeoPosition? current;

  /// Número de suscripciones activas a `track`.
  int activeTracks = 0;

  /// Número total de llamadas a `track`.
  int trackCalls = 0;

  /// Filtro de distancia de la última llamada a `track`.
  int? lastDistanceFilter;

  StreamController<Result<GeoPosition>>? _controller;

  /// Emite una posición a la suscripción activa (si existe).
  void emit(GeoPosition position) {
    final c = _controller;
    if (c != null && !c.isClosed && c.hasListener) c.add(right(position));
  }

  /// Emite un fallo a la suscripción activa (si existe).
  void emitFailure(HardwareFailure failure) {
    final c = _controller;
    if (c != null && !c.isClosed && c.hasListener) c.add(left(failure));
  }

  @override
  Future<Result<LocationServiceStatus>> status() async => right(serviceStatus);

  @override
  Future<Result<GeoPosition>> currentPosition(AccuracyLevel accuracy) async {
    final p = current;
    return p == null ? left(const TimeoutFailure('sin posición')) : right(p);
  }

  @override
  Stream<Result<GeoPosition>> track({
    required AccuracyLevel accuracy,
    required int distanceFilterMeters,
  }) {
    trackCalls++;
    lastDistanceFilter = distanceFilterMeters;
    late final StreamController<Result<GeoPosition>> controller;
    controller = StreamController<Result<GeoPosition>>(
      onListen: () => activeTracks++,
      onCancel: () {
        activeTracks--;
        if (identical(_controller, controller)) _controller = null;
      },
    );
    _controller = controller;
    return controller.stream;
  }

  @override
  Future<Result<void>> openLocationSettings() async => right(null);
}

/// Servicio de ubicación por IP que nunca hace peticiones de red.
class MockIpLocationService implements IpLocationService {
  int calls = 0;

  @override
  Future<Result<GeoPosition>> approximate({required bool userConsented}) async {
    calls++;
    return left(const PermissionFailure('sin consentimiento'));
  }
}
