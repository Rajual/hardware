import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/gps/domain/accuracy_level.dart';
import 'package:hardware/features/gps/domain/geo_position.dart';
import 'package:hardware/features/gps/domain/gps_service.dart';
import 'package:hardware/features/gps/domain/ip_location_service.dart';
import 'package:hardware/features/gps/presentation/bloc/gps_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGps extends Mock implements GpsService {}

class _MockIp extends Mock implements IpLocationService {}

const _gpsPosition = GeoPosition(
  latitude: 1.5,
  longitude: 2.5,
  source: PositionSource.gps,
  accuracy: 5,
);
const _ipPosition = GeoPosition(
  latitude: 10,
  longitude: 20,
  source: PositionSource.ip,
);

void main() {
  late _MockGps gps;
  late _MockIp ip;

  setUpAll(() {
    registerFallbackValue(AccuracyLevel.medium);
  });

  setUp(() {
    gps = _MockGps();
    ip = _MockIp();
  });

  GpsBloc build() => GpsBloc(gpsService: gps, ipService: ip);

  test('estado inicial: coordenadas ocultas, precisión media, filtro 10 m', () {
    final bloc = build();
    expect(bloc.state.coordinatesVisible, isFalse);
    expect(bloc.state.accuracy, AccuracyLevel.medium);
    expect(bloc.state.distanceFilterMeters, 10);
    expect(bloc.state.tracking, isFalse);
    bloc.close();
  });

  blocTest<GpsBloc, GpsState>(
    'GpsStarted: publica el estado del servicio',
    setUp: () => when(
      () => gps.status(),
    ).thenAnswer((_) async => right(LocationServiceStatus.enabled)),
    build: build,
    act: (b) => b.add(const GpsStarted()),
    expect: () => [
      const GpsState(serviceStatus: LocationServiceStatus.enabled),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsStarted: fallo tipado se expone en el estado',
    setUp: () => when(
      () => gps.status(),
    ).thenAnswer((_) async => left(const UnsupportedFailure('sin GPS'))),
    build: build,
    act: (b) => b.add(const GpsStarted()),
    expect: () => [const GpsState(failure: UnsupportedFailure('sin GPS'))],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsPositionRequested: éxito conserva la posición',
    setUp: () => when(
      () => gps.currentPosition(any()),
    ).thenAnswer((_) async => right(_gpsPosition)),
    build: build,
    act: (b) => b.add(const GpsPositionRequested()),
    expect: () => [
      const GpsState(loading: true),
      const GpsState(position: _gpsPosition),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsPositionRequested: fallo de permiso es tipado y sin consentimiento IP',
    setUp: () => when(
      () => gps.currentPosition(any()),
    ).thenAnswer((_) async => left(const PermissionFailure('denegado'))),
    build: build,
    act: (b) => b.add(const GpsPositionRequested()),
    expect: () => [
      const GpsState(loading: true),
      const GpsState(failure: PermissionFailure('denegado')),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsPositionRequested: sin soporte solicita consentimiento IP',
    setUp: () => when(
      () => gps.currentPosition(any()),
    ).thenAnswer((_) async => left(const UnsupportedFailure('sin GPS'))),
    build: build,
    act: (b) => b.add(const GpsPositionRequested()),
    expect: () => [
      const GpsState(loading: true),
      const GpsState(
        failure: UnsupportedFailure('sin GPS'),
        ipConsentRequired: true,
      ),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsAccuracyChanged: actualiza la precisión',
    build: build,
    act: (b) => b.add(const GpsAccuracyChanged(AccuracyLevel.high)),
    expect: () => [const GpsState(accuracy: AccuracyLevel.high)],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsTrackingToggled: activa, recibe posición y desactiva',
    setUp: () {
      final controller = StreamController<Result<GeoPosition>>();
      when(
        () => gps.track(
          accuracy: any(named: 'accuracy'),
          distanceFilterMeters: any(named: 'distanceFilterMeters'),
        ),
      ).thenAnswer((_) {
        controller.add(right(_gpsPosition));
        return controller.stream;
      });
    },
    build: build,
    act: (b) async {
      b.add(const GpsTrackingToggled(enabled: true));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      b.add(const GpsTrackingToggled(enabled: false));
    },
    wait: const Duration(milliseconds: 100),
    expect: () => [
      const GpsState(tracking: true),
      const GpsState(tracking: true, position: _gpsPosition),
      const GpsState(position: _gpsPosition),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsTrackingToggled: fallo tipado detiene el rastreo y conserva posición',
    setUp: () =>
        when(
          () => gps.track(
            accuracy: any(named: 'accuracy'),
            distanceFilterMeters: any(named: 'distanceFilterMeters'),
          ),
        ).thenAnswer(
          (_) => Stream.fromIterable([
            right<HardwareFailure, GeoPosition>(_gpsPosition),
            left<HardwareFailure, GeoPosition>(
              const IoFailure('señal perdida'),
            ),
          ]),
        ),
    build: build,
    act: (b) => b.add(const GpsTrackingToggled(enabled: true)),
    wait: const Duration(milliseconds: 100),
    expect: () => [
      const GpsState(tracking: true),
      const GpsState(tracking: true, position: _gpsPosition),
      const GpsState(
        position: _gpsPosition,
        failure: IoFailure('señal perdida'),
      ),
    ],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsDistanceFilterChanged: aplica el filtro acotado',
    build: build,
    act: (b) => b.add(const GpsDistanceFilterChanged(50)),
    expect: () => [const GpsState(distanceFilterMeters: 50)],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsCoordinatesRevealToggled: alterna la visibilidad',
    build: build,
    act: (b) => b
      ..add(const GpsCoordinatesRevealToggled())
      ..add(const GpsCoordinatesRevealToggled()),
    expect: () => [const GpsState(coordinatesVisible: true), const GpsState()],
  );

  blocTest<GpsBloc, GpsState>(
    'GpsIpConsentAnswered(true): usa la posición aproximada por IP',
    setUp: () => when(
      () => ip.approximate(userConsented: true),
    ).thenAnswer((_) async => right(_ipPosition)),
    build: build,
    act: (b) => b.add(const GpsIpConsentAnswered(consented: true)),
    expect: () => [
      const GpsState(loading: true),
      const GpsState(position: _ipPosition),
    ],
    verify: (_) => verify(() => ip.approximate(userConsented: true)).called(1),
  );

  blocTest<GpsBloc, GpsState>(
    'GpsIpConsentAnswered(false): se expone el fallo tipado, sin coordenadas '
    'simuladas',
    setUp: () => when(() => ip.approximate(userConsented: false)).thenAnswer(
      (_) async => left(const PermissionFailure('sin consentimiento')),
    ),
    build: build,
    act: (b) => b.add(const GpsIpConsentAnswered(consented: false)),
    expect: () => [
      const GpsState(loading: true),
      const GpsState(failure: PermissionFailure('sin consentimiento')),
    ],
    verify: (b) => expect(b.state.position, isNull),
  );

  blocTest<GpsBloc, GpsState>(
    'GpsIpConsentAnswered(true): el fallo de red se expone como error '
    'tipado, sin coordenadas simuladas',
    setUp: () => when(
      () => ip.approximate(userConsented: true),
    ).thenAnswer((_) async => left(const TimeoutFailure('10 s'))),
    build: build,
    act: (b) => b.add(const GpsIpConsentAnswered(consented: true)),
    expect: () => [
      const GpsState(loading: true),
      const GpsState(failure: TimeoutFailure('10 s')),
    ],
    verify: (b) => expect(b.state.position, isNull),
  );
}
