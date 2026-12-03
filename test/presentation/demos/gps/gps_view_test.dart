import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/design_system/design_system.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
import 'package:hardware/features/gps/domain/accuracy_level.dart';
import 'package:hardware/features/gps/domain/geo_position.dart';
import 'package:hardware/features/gps/domain/gps_service.dart';
import 'package:hardware/features/gps/domain/ip_location_service.dart';
import 'package:hardware/features/gps/presentation/bloc/gps_bloc.dart';
import 'package:hardware/features/gps/presentation/view/gps_view.dart';

import '../../../support/mocks/mock_permission_gateway.dart';

class _FakeGpsService implements GpsService {
  @override
  Future<Result<LocationServiceStatus>> status() async =>
      right(LocationServiceStatus.enabled);

  @override
  Future<Result<GeoPosition>> currentPosition(AccuracyLevel accuracy) async =>
      right(
        const GeoPosition(
          latitude: 19.4326,
          longitude: -99.1332,
          accuracy: 12.0,
          source: PositionSource.gps,
        ),
      );

  @override
  Stream<Result<GeoPosition>> track({
    required AccuracyLevel accuracy,
    required int distanceFilterMeters,
  }) => const Stream.empty();

  @override
  Future<Result<void>> openLocationSettings() async => right(null);
}

class _FakeIpService implements IpLocationService {
  @override
  Future<Result<GeoPosition>> approximate({required bool userConsented}) async =>
      left(const UnknownFailure('unused'));
}

void main() {
  testWidgets(
    'muestra estado del servicio y obtiene posición oculta por defecto',
    (tester) async {
      final gateway = MockPermissionGateway(
        initial: {AppPermission.locationWhenInUse: PermissionState.granted},
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.standard,
          home: GpsView(
            createBloc: () => GpsBloc(
              gpsService: _FakeGpsService(),
              ipService: _FakeIpService(),
            ),
            permissionGateway: gateway,
            onOpenLocationSettings: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(GpsStrings.title), findsOneWidget);
      expect(find.text(GpsStrings.getPosition), findsOneWidget);

      await tester.tap(find.text(GpsStrings.getPosition));
      await tester.pumpAndSettle();

      expect(find.text(GpsStrings.hiddenCoordinates), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.text(GpsStrings.showCoordinates));
      await tester.pumpAndSettle();

      expect(find.text('19.43260, -99.13320'), findsOneWidget);
    },
  );
}
