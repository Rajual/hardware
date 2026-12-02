import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/components/demo_scaffold.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/features/gps/domain/geo_position.dart';
import 'package:hardware/features/gps/presentation/bloc/gps_bloc.dart';
import 'package:hardware/features/gps/presentation/bloc/trail_cubit.dart';
import 'package:hardware/features/gps/presentation/view/gps_view.dart';

import '../../../support/mocks/mock_gps_service.dart';
import '../../../support/mocks/mock_permission_gateway.dart';

/// Posición de prueba; 0.0002° de latitud equivalen a unos 22 m.
GeoPosition _fix(double dLat, {double accuracy = 5}) => GeoPosition(
  latitude: 40.4168 + dLat,
  longitude: -3.7038,
  source: PositionSource.gps,
  accuracy: accuracy,
);

Widget _host(
  MockGpsService gps, {
  LifecycleCoordinator? coordinator,
  double textScale = 1,
}) {
  return MaterialApp(
    theme: AppTheme.standard,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: GpsView(
      createBloc: () =>
          GpsBloc(gpsService: gps, ipService: MockIpLocationService()),
      permissionGateway: MockPermissionGateway(),
      onOpenLocationSettings: () {},
      coordinator: coordinator,
    ),
  );
}

/// Deja avanzar los futuros completados fuera de la zona de prueba (por
/// ejemplo `StreamSubscription.cancel`) y después reconstruye.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _teardown(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await _settle(tester);
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _startTracking(WidgetTester tester) =>
    _tapVisible(tester, find.byType(Switch));

void main() {
  testWidgets('filtro de 5 m, indicador y rastreo con el mock de GPS', (
    tester,
  ) async {
    final gps = MockGpsService();
    await tester.pumpWidget(_host(gps));
    await _settle(tester);

    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);
    expect(find.text('${GpsStrings.distanceFilterInfo}: 5 m'), findsOneWidget);

    await _startTracking(tester);
    expect(gps.activeTracks, 1);
    expect(gps.lastDistanceFilter, 5);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    await _teardown(tester);
    expect(gps.activeTracks, 0);
  });

  testWidgets('coordenadas ocultas por defecto; distancia y precisión', (
    tester,
  ) async {
    final gps = MockGpsService();
    await tester.pumpWidget(_host(gps));
    await _settle(tester);
    await _startTracking(tester);

    gps.emit(_fix(0));
    await _settle(tester);
    gps.emit(_fix(0.0002));
    await _settle(tester);

    expect(find.text(GpsStrings.hiddenCoordinates), findsOneWidget);
    expect(find.textContaining('Latitud'), findsNothing);
    expect(find.textContaining('40.41'), findsNothing);
    expect(
      find.text('${GpsStrings.currentAccuracyLabel}: 5.0 m'),
      findsOneWidget,
    );
    final distance = tester.widget<Text>(find.byKey(const Key('gps_distance')));
    expect(distance.data, isNot('${GpsStrings.distanceLabel}: 0.0 m'));

    await _tapVisible(tester, find.text(GpsStrings.showCoordinates));
    expect(find.textContaining('Latitud'), findsOneWidget);
    await _tapVisible(tester, find.text(GpsStrings.hideCoordinates));
    expect(find.textContaining('Latitud'), findsNothing);
    await _teardown(tester);
  });

  testWidgets('reto "caminar 20 metros" se completa con fixes precisos', (
    tester,
  ) async {
    final gps = MockGpsService();
    await tester.pumpWidget(_host(gps));
    await _settle(tester);
    await _startTracking(tester);
    await _tapVisible(tester, find.byKey(const Key('challenge_start')));

    gps.emit(_fix(0));
    await _settle(tester);
    // Un fix impreciso no suma distancia.
    gps.emit(_fix(0.001, accuracy: 80));
    await _settle(tester);
    expect(find.text('${GpsStrings.distanceLabel}: 0.0 m'), findsOneWidget);

    gps.emit(_fix(0.0002));
    await _settle(tester);
    expect(
      find.textContaining('Completado'),
      findsWidgets,
    );
    await _teardown(tester);
  });

  testWidgets('rastro desactivado por defecto con aviso de privacidad', (
    tester,
  ) async {
    final gps = MockGpsService();
    await tester.pumpWidget(_host(gps));
    await _settle(tester);

    expect(find.text('El rastro se dibuja solo en la memoria de la aplicación, en metros desde tu primer punto. No se guarda ni se envía.'), findsOneWidget);
    expect(find.byKey(const Key('trail_disabled_info')), findsOneWidget);
    expect(find.byKey(const Key('trail_canvas')), findsNothing);

    await _startTracking(tester);
    await _tapVisible(tester, find.byKey(const Key('trail_enable')));
    expect(find.byKey(const Key('trail_canvas')), findsOneWidget);
    // El aviso sigue visible con el rastro activo.
    expect(find.text('El rastro se dibuja solo en la memoria de la aplicación, en metros desde tu primer punto. No se guarda ni se envía.'), findsOneWidget);

    gps.emit(_fix(0));
    await _settle(tester);
    gps.emit(_fix(0.0002));
    await _settle(tester);

    final clear = find.byKey(const Key('trail_clear'));
    expect(tester.widget<OutlinedButton>(clear).onPressed, isNotNull);
    await _tapVisible(tester, clear);
    expect(tester.widget<OutlinedButton>(clear).onPressed, isNull);

    // Al salir de la demo el rastro se descarta (no queda ningún cubit vivo).
    gps.emit(_fix(0.0004));
    await _settle(tester);
    await _teardown(tester);
    expect(TrailCubit.clearAllLive(), 0);
  });

  testWidgets('fallo de rastreo muestra el explicador con reintento', (
    tester,
  ) async {
    final gps = MockGpsService();
    await tester.pumpWidget(_host(gps));
    await _settle(tester);
    await _startTracking(tester);

    gps.emitFailure(const TimeoutFailure('sin señal'));
    await _settle(tester);

    expect(find.byKey(const Key('failure_cause')), findsOneWidget);
    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);
    final retry = find.byKey(const Key('failure_retry'));
    final size = tester.getSize(retry);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    gps.current = _fix(0);
    await _tapVisible(tester, retry);
    expect(find.byKey(const Key('failure_cause')), findsNothing);
    expect(find.text(GpsStrings.hiddenCoordinates), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('pausa y reanudación del rastreo con LifecycleCoordinator', (
    tester,
  ) async {
    final coordinator = LifecycleCoordinator(attach: false);
    final gps = MockGpsService();
    await tester.pumpWidget(_host(gps, coordinator: coordinator));
    await _settle(tester);
    await _startTracking(tester);
    expect(coordinator.subscriptions, hasLength(1));
    expect(gps.activeTracks, 1);

    final paused = coordinator.pauseAll();
    await _settle(tester);
    await paused;
    expect(gps.activeTracks, 0);
    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);

    final resumed = coordinator.resumeAll();
    await _settle(tester);
    expect(await resumed, isEmpty);
    expect(gps.activeTracks, 1);
    expect(gps.trackCalls, 2);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);

    await _teardown(tester);
    expect(coordinator.subscriptions, isEmpty);
    await coordinator.dispose();
  });

  testWidgets('accesibilidad: 320 dp, escala 2.0, semántica y fuente mínima', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final gps = MockGpsService();
    await tester.pumpWidget(_host(gps, textScale: 2));
    await _settle(tester);
    await _startTracking(tester);
    gps.emit(_fix(0));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.byKey(const Key('gps_distance'))).label,
      contains(GpsStrings.distanceLabel),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
    await _teardown(tester);
  });
}
