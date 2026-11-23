import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/templates/demo_scaffold.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';
import 'package:hardware/core/sensor_stream/sampling_rate.dart';
import 'package:hardware/features/accelerometer/domain/accelerometer_service.dart';
import 'package:hardware/features/accelerometer/presentation/bloc/accelerometer_bloc.dart';
import 'package:hardware/features/accelerometer/presentation/view/accelerometer_view.dart';

import '../../../support/mocks/flaky_sensor_services.dart';
import '../../../support/mocks/mock_accelerometer_service.dart';

DateTime Function() _clock() {
  var n = 0;
  final base = DateTime.utc(2024);
  return () => base.add(Duration(milliseconds: 250 * n++));
}

Widget _host(
  AccelerometerService service, {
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
    home: BlocProvider<AccelerometerBloc>(
      create: (_) =>
          AccelerometerBloc(service: service)..add(const AccelStarted()),
      child: AccelerometerView(coordinator: coordinator),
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
  testWidgets('conserva el dato crudo X/Y/Z, indicador y selector', (
    tester,
  ) async {
    final service = MockAccelerometerService(clock: _clock());
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    expect(find.textContaining('X: '), findsOneWidget);
    expect(find.textContaining('Y: '), findsOneWidget);
    expect(find.textContaining('Z: '), findsOneWidget);
    expect(find.text('X: --'), findsNothing);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    expect(find.text('Frecuencia de muestreo'), findsOneWidget);
    for (final r in SamplingRate.values) {
      expect(find.text(AccelerometerStrings.rate(r)), findsOneWidget);
    }
    // Nivel burbuja con ángulo en grados.
    expect(find.byKey(const Key('bubble_angle')), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('cambiar la frecuencia selecciona el chip y sigue activo', (
    tester,
  ) async {
    final service = MockAccelerometerService(clock: _clock());
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    await tester.ensureVisible(
      find.text(AccelerometerStrings.rate(SamplingRate.game)),
    );
    await tester.tap(find.text(AccelerometerStrings.rate(SamplingRate.game)));
    await _settle(tester);

    final chip = tester.widget<ChoiceChip>(
      find.widgetWithText(
        ChoiceChip,
        AccelerometerStrings.rate(SamplingRate.game),
      ),
    );
    expect(chip.selected, isTrue);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    await _teardown(tester);
  });

  testWidgets('banner de fallo con reintento; conserva la última muestra', (
    tester,
  ) async {
    final service = FlakyAccelerometerService(
      MockAccelerometerService(clock: _clock()),
    );
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    await tester.pump(const Duration(seconds: 1));
    // ignore: avoid_print
    print(
      'DBG ${tester.element(find.byType(AccelerometerView)).read<AccelerometerBloc>().state}',
    );
    expect(find.byKey(const Key('failure_cause')), findsOneWidget);
    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);
    expect(find.byKey(const Key('failure_retry')), findsOneWidget);
    final size = tester.getSize(find.byKey(const Key('failure_retry')));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));

    service.failing = false;
    await tester.ensureVisible(find.byKey(const Key('failure_retry')));
    await tester.tap(find.byKey(const Key('failure_retry')));
    await _settle(tester);

    expect(find.byKey(const Key('failure_cause')), findsNothing);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    expect(find.text('X: --'), findsNothing);
    await _teardown(tester);
  });

  testWidgets('pausa y reanudación con LifecycleCoordinator', (tester) async {
    final coordinator = LifecycleCoordinator(attach: false);
    final service = MockAccelerometerService(clock: _clock());
    await tester.pumpWidget(_host(service, coordinator: coordinator));
    await _settle(tester);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);
    expect(coordinator.subscriptions, hasLength(1));

    final paused = coordinator.pauseAll();
    await _settle(tester);
    await paused;
    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);

    // La reanudación espera un temporizador de la zona de prueba: se avanza
    // el reloj antes de esperar el resultado.
    final resumed = coordinator.resumeAll();
    await _settle(tester);
    expect(await resumed, isEmpty);
    expect(find.text(DemoScaffoldStrings.subscriptionActive), findsOneWidget);

    await _teardown(tester);
    expect(coordinator.subscriptions, isEmpty);
    await coordinator.dispose();
  });

  testWidgets('reto: Iniciar visible con objetivo táctil ≥ 48 dp', (
    tester,
  ) async {
    final service = MockAccelerometerService(clock: _clock());
    await tester.pumpWidget(_host(service));
    await _settle(tester);

    final start = find.byKey(const Key('challenge_start'));
    await tester.ensureVisible(start);
    final size = tester.getSize(start);
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    await tester.tap(start);
    await _settle(tester);
    expect(tester.takeException(), isNull);
    await _teardown(tester);
  });

  testWidgets('accesibilidad: 320 dp, escala 2.0, semántica y fuente mínima', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final service = MockAccelerometerService(clock: _clock());
    await tester.pumpWidget(_host(service, textScale: 2));
    await _settle(tester);

    expect(tester.takeException(), isNull);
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
