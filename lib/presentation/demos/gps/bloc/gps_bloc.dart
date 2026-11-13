import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' show Either;

import '../../../../domain/entities/geo_position.dart';
import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/rules/validators.dart';
import '../../../../domain/services/gps_service.dart';
import '../../../../domain/services/ip_location_service.dart';
import 'gps_event.dart';
import 'gps_state.dart';

export 'gps_event.dart';
export 'gps_state.dart';

/// Orquesta la demo de GPS con fallback por IP (solo con consentimiento).
class GpsBloc extends Bloc<GpsEvent, GpsState> {
  GpsBloc({
    required GpsService gpsService,
    required IpLocationService ipService,
  }) : _gps = gpsService,
       _ip = ipService,
       super(const GpsState()) {
    on<GpsStarted>(_onStarted);
    on<GpsPositionRequested>(_onPositionRequested, transformer: droppable());
    on<GpsAccuracyChanged>(_onAccuracyChanged);
    on<GpsTrackingToggled>(_onTrackingToggled, transformer: restartable());
    on<GpsDistanceFilterChanged>(_onDistanceChanged);
    on<GpsCoordinatesRevealToggled>(
      (event, emit) =>
          emit(state.copyWith(coordinatesVisible: !state.coordinatesVisible)),
    );
    on<GpsIpConsentAnswered>(_onConsent);
    on<GpsTrackUpdated>(_onTrackUpdated, transformer: sequential());
  }

  final GpsService _gps;
  final IpLocationService _ip;
  StreamSubscription<Result<GeoPosition>>? _trackSub;

  Future<void> _onStarted(GpsStarted event, Emitter<GpsState> emit) async {
    final result = await _gps.status();
    result.fold(
      (f) => emit(state.copyWith(failure: f)),
      (s) => emit(state.copyWith(serviceStatus: s, clearFailure: true)),
    );
  }

  Future<void> _onPositionRequested(
    GpsPositionRequested event,
    Emitter<GpsState> emit,
  ) async {
    emit(state.copyWith(loading: true, clearFailure: true));
    final result = await _gps.currentPosition(state.accuracy);
    await result.fold(
      (failure) async {
        // Sin GPS disponible: ofrecer el fallback por IP con consentimiento.
        if (failure is UnsupportedFailure ||
            failure is TimeoutFailure && state.position == null) {
          emit(
            state.copyWith(
              loading: false,
              failure: failure,
              ipConsentRequired: true,
            ),
          );
        } else {
          emit(state.copyWith(loading: false, failure: failure));
        }
      },
      (position) async => emit(
        state.copyWith(
          loading: false,
          position: position,
          ipConsentRequired: false,
          clearFailure: true,
        ),
      ),
    );
  }

  void _onAccuracyChanged(GpsAccuracyChanged event, Emitter<GpsState> emit) {
    emit(state.copyWith(accuracy: event.accuracy));
  }

  void _onDistanceChanged(
    GpsDistanceFilterChanged event,
    Emitter<GpsState> emit,
  ) {
    emit(
      state.copyWith(distanceFilterMeters: clampDistanceFilter(event.meters)),
    );
  }

  Future<void> _onTrackingToggled(
    GpsTrackingToggled event,
    Emitter<GpsState> emit,
  ) async {
    await _cancelTracking();
    if (!event.enabled) {
      emit(state.copyWith(tracking: false));
      return;
    }
    _trackSub = _gps
        .track(
          accuracy: state.accuracy,
          distanceFilterMeters: state.distanceFilterMeters,
        )
        .listen(
          (result) => add(GpsTrackUpdated(result)),
          onError: (Object e) => add(
            GpsTrackUpdated(
              Either<HardwareFailure, GeoPosition>.left(
                const UnknownFailure('Error de rastreo'),
              ),
            ),
          ),
        );
    emit(state.copyWith(tracking: true, clearFailure: true));
  }

  void _onTrackUpdated(GpsTrackUpdated event, Emitter<GpsState> emit) {
    final result = event.result;
    if (result is! Result<GeoPosition>) return;
    result.fold(
      (failure) {
        // Se conserva la última posición y se marca el rastreo inactivo.
        _trackSub?.cancel();
        _trackSub = null;
        emit(state.copyWith(tracking: false, failure: failure));
      },
      (position) => emit(
        state.copyWith(position: position, tracking: true, clearFailure: true),
      ),
    );
  }

  Future<void> _onConsent(
    GpsIpConsentAnswered event,
    Emitter<GpsState> emit,
  ) async {
    emit(state.copyWith(ipConsentRequired: false, loading: true));
    // Sin consentimiento, `IpLocationService.approximate` no hace ninguna
    // petición de red y devuelve un fallo de permiso de inmediato
    // (Requisitos 5.10, 5.11, 14.3, 14.4). Con consentimiento, hace una única
    // petición HTTPS; un fallo se muestra con reintento, nunca con
    // coordenadas simuladas.
    final result = await _ip.approximate(userConsented: event.consented);
    result.fold(
      (failure) => emit(state.copyWith(loading: false, failure: failure)),
      (position) => emit(
        state.copyWith(loading: false, position: position, clearFailure: true),
      ),
    );
  }

  Future<void> _cancelTracking() async {
    final sub = _trackSub;
    _trackSub = null;
    if (sub != null) {
      await sub.cancel().timeout(
        const Duration(milliseconds: 500),
        onTimeout: () {},
      );
    }
  }

  @override
  Future<void> close() async {
    await _cancelTracking();
    return super.close();
  }
}
