import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/molecules/sensor_demo_widgets.dart';
import 'package:hardware/core/design_system/templates/demo_scaffold.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/features/light_sensor/domain/light_sensor_service.dart';
import 'package:hardware/features/light_sensor/presentation/bloc/light_bloc.dart';
import 'package:hardware/features/light_sensor/presentation/view/light_view.dart';

import '../../../support/mocks/flaky_sensor_services.dart';
import '../../../support/mocks/mock_light_sensor_service.dart';

/// Reloj determinista: cada muestra llega 250 ms después de la anterior, de
/// modo que el limitador de 30/s del Bloc nunca la descarta.
DateTime Function() _clock() {
  var n = 0;
  final base = DateTime.utc(2024);
  return () => base.add(Duration(milliseconds: 250 * n++));
}

Widget _host(
  LightSensorService service, {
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
    home: BlocProvider<LightBloc>(
      create: (_) =>
          LightBloc(service: service, clock: _clock())
            ..add(const SensorStarted()),
      child: LightView(coordinator: coordinator),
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

void main() {
  testWidgets('conserva el dato crudo en lux, medidor, indicador y selector', (
    tester,
  ) async {
    final service = MockLightSensorService(initialLux: 300);
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    expect(find.text('300 lx'), findsOneWidget);
    expect(find.byKey(const Key('level_meter_bar')), findsOneWidget);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    expect(find.byType(SensorRateSelector), findsOneWidget);

    service.setLux(1500);
    await _settle(tester);
    expect(find.text('1500 lx'), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('el selector de frecuencia marca la opción elegida', (
    tester,
  ) async {
    final service = MockLightSensorService();
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    final label = SensorDemoStrings.rate(SamplingRate.game);
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await _settle(tester);

    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, label),
    );
    expect(chip.selected, isTrue);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('banner de fallo con reintento que vuelve a suscribirse', (
    tester,
  ) async {
    final service = FlakyLightSensorService(
      MockLightSensorService(initialLux: 42),
    );
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    expect(find.byKey(const Key('failure_cause')), findsOneWidget);
    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);
    final retry = find.byKey(const Key('failure_retry'));
    final size = tester.getSize(retry);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    service.failing = false;
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await _settle(tester);

    expect(service.watchCalls, 2);
    expect(find.byKey(const Key('failure_cause')), findsNothing);
    expect(find.text('42 lx'), findsOneWidget);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('reto: anuncia la categoría al cambiar la iluminancia', (
    tester,
  ) async {
    final service = MockLightSensorService(initialLux: 300);
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    final announcement = find.byKey(const Key('light_category_announcement'));
    expect(announcement, findsNothing);

    final start = find.byKey(const Key('challenge_start'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await _settle(tester);
    expect(find.text('Categoría: Interior'), findsOneWidget);

    service.setLux(2);
    await _settle(tester);
    expect(find.text('Categoría: Oscuro'), findsOneWidget);

    // Con iluminancia constante el Bloc no emite estados nuevos: la
    // categoría anunciada no cambia ni se repite.
    service.setLux(2);
    await _settle(tester);
    expect(find.text('Categoría: Oscuro'), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('pausa y reanudación con LifecycleCoordinator', (tester) async {
    final coordinator = LifecycleCoordinator(attach: false);
    final service = MockLightSensorService(initialLux: 120);
    await tester.pumpWidget(_host(service, coordinator: coordinator));
    await _settle(tester);
    expect(coordinator.subscriptions, hasLength(1));
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);

    final paused = coordinator.pauseAll();
    await _settle(tester);
    await paused;
    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);
    // Se conserva el último dato crudo durante la pausa.
    expect(find.text('120 lx'), findsOneWidget);

    final resumed = coordinator.resumeAll();
    await _settle(tester);
    expect(await resumed, isEmpty);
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

    final service = MockLightSensorService(initialLux: 300);
    await tester.pumpWidget(_host(service, textScale: 2));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(
      tester.getSemantics(find.text('300 lx')).label,
      LightStrings.semantics('300'),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      final size = t.style?.fontSize;
      if (size != null) expect(size, greaterThanOrEqualTo(kMinFontSize));
    }
    handle.dispose();
    await _teardown(tester);
  });
}
