import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/app/features_catalog.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
import 'package:hardware/features/home/domain/card_rules.dart';
import 'package:hardware/features/home/presentation/bloc/home_bloc.dart';
import 'package:hardware/features/home/presentation/home_page.dart';
import 'package:hardware/features/home/presentation/home_strings.dart';
import 'package:hardware/features/home/presentation/widgets/hardware_card.dart';

import '../support/mocks/mock_permission_gateway.dart';

/// Pruebas de widget del Menu_Principal (Req. 1.1, 1.2, 1.5, 1.8, 16.4).
void main() {
  late MockPermissionGateway gateway;
  late HomeBloc bloc;

  setUp(() {
    gateway = MockPermissionGateway(
      initial: {
        AppPermission.camera: PermissionState.denied,
        AppPermission.locationWhenInUse: PermissionState.permanentlyDenied,
      },
    );
  });

  Future<void> pumpHome(WidgetTester tester, Size size) async {
    // El bloc se crea dentro de la zona de la prueba para usar el reloj falso.
    bloc = HomeBloc(
      platform: AppPlatform.android,
      permissions: gateway,
      availabilityMatrix: catalogAvailabilityMatrix,
      featurePermissions: catalogHomePermissions,
    );
    addTearDown(bloc.close);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.standard,
        home: HomePage(
          contrast: HighContrastController(),
          onOpenDemo: (_) async {},
          onOpenTheory: () {},
          onOpenPermissions: () {},
        ),
        builder: (context, child) =>
            BlocProviderHost(bloc: bloc, child: child!),
      ),
    );
    bloc.add(const HomeStarted());
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(bloc.state.loading, isFalse);
  }

  PermissionState expectedPermission(ComponentId id) {
    final p = catalogHomePermissions[id];
    if (p == null) return PermissionState.notRequired;
    return switch (p) {
      AppPermission.camera => PermissionState.denied,
      AppPermission.locationWhenInUse => PermissionState.permanentlyDenied,
      _ => PermissionState.granted,
    };
  }

  void verifyCards(WidgetTester tester) {
    final cards = {for (final c in bloc.state.cards) c.id: c};
    for (final id in ComponentId.values) {
      final model = cards[id]!;
      final finder = find.byKey(ValueKey('card_${id.name}'));
      expect(finder, findsOneWidget, reason: 'tarjeta ${id.name}');
      expect(model.permission, expectedPermission(id), reason: id.name);
      for (final text in [
        componentName(id),
        availabilityText(model.availability),
        permissionText(model.permission),
      ]) {
        expect(
          find.descendant(of: finder, matching: find.text(text)),
          findsOneWidget,
          reason: '${id.name}: $text',
        );
      }
    }
  }

  const sizes = {
    'compacto (<600 dp)': Size(400, 800),
    'amplio (>=600 dp)': Size(1200, 900),
  };

  for (final entry in sizes.entries) {
    group('ancho ${entry.key}', () {
      testWidgets('muestra nombre, disponibilidad y permiso en cada tarjeta', (
        tester,
      ) async {
        await pumpHome(tester, entry.value);
        verifyCards(tester);
      });

      testWidgets('muestra las 21 tarjetas', (tester) async {
        await pumpHome(tester, entry.value);
        expect(find.byType(HardwareCard), findsNWidgets(21));
        expect(ComponentId.values.length, 21);
      });

      testWidgets('ordena Biometría, Acelerómetro y GPS primero', (
        tester,
      ) async {
        await pumpHome(tester, entry.value);
        final names = tester
            .widgetList<HardwareCard>(find.byType(HardwareCard))
            .map((c) => c.model.name)
            .toList();
        expect(names.take(3), ['Biometría', 'Acelerómetro', 'GPS']);
        expect(
          tester
              .widgetList<HardwareCard>(find.byType(HardwareCard))
              .map((c) => c.model.id)
              .toList(),
          homeOrder,
        );
      });
    });
  }

  testWidgets(
    'marca como No soportado y muestra motivo real cuando la sonda reporta ausencia de hardware',
    (tester) async {
      const fakeProbe = _FakeDeviceHardwareProbe({
        ComponentId.accelerometer: HardwareProbeDetail(
          outcome: ProbeOutcome.ok,
          hardwareInfo: 'LSM6DSOTR Accelerometer · STM',
        ),
        ComponentId.barometer: HardwareProbeDetail(
          outcome: ProbeOutcome.noHardware,
          reason:
              'Este dispositivo no cuenta con sensor barométrico (presión).',
        ),
      });

      final probedBloc = HomeBloc(
        platform: AppPlatform.android,
        permissions: gateway,
        deviceProbe: fakeProbe,
        availabilityMatrix: catalogAvailabilityMatrix,
        featurePermissions: catalogHomePermissions,
      );
      addTearDown(probedBloc.close);

      final opened = <ComponentId>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.standard,
          home: HomePage(
            contrast: HighContrastController(),
            onOpenDemo: (id) async => opened.add(id),
            onOpenTheory: () {},
            onOpenPermissions: () {},
          ),
          builder: (context, child) =>
              BlocProviderHost(bloc: probedBloc, child: child!),
        ),
      );
      probedBloc.add(const HomeStarted());
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      final cards = {for (final c in probedBloc.state.cards) c.id: c};
      expect(cards[ComponentId.barometer]!.availability, Availability.unsupported);
      expect(
        cards[ComponentId.barometer]!.blockedReason,
        'Este dispositivo no cuenta con sensor barométrico (presión).',
      );
      expect(
        cards[ComponentId.accelerometer]!.hardwareInfo,
        'LSM6DSOTR Accelerometer · STM',
      );

      expect(
        find.text('LSM6DSOTR Accelerometer · STM'),
        findsOneWidget,
      );
      expect(
        find.text('Este dispositivo no cuenta con sensor barométrico (presión).'),
        findsOneWidget,
      );
      expect(
        find.text(HomeStrings.hardwareSummary(20, 21)),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'filtra tarjetas por categoría, búsqueda de texto y permite limpiar filtros',
    (tester) async {
      await pumpHome(tester, const Size(1200, 900));
      expect(find.byType(HardwareCard), findsNWidgets(21));

      // Filtrar por categoría "Nativo (3)"
      await tester.tap(find.byKey(const ValueKey('home_category_native')));
      await tester.pumpAndSettle();
      expect(find.byType(HardwareCard), findsNWidgets(3));
      expect(find.text('Platform Channels'), findsOneWidget);
      expect(find.text('FFI'), findsOneWidget);
      expect(find.text('Platform Views'), findsOneWidget);

      // Buscar dentro de la categoría por "ffigen"
      await tester.enterText(
        find.byKey(const Key('home_search_field')),
        'ffigen',
      );
      await tester.pumpAndSettle();
      expect(find.byType(HardwareCard), findsNWidgets(1));
      expect(find.text('FFI'), findsOneWidget);

      // Búsqueda sin coincidencias muestra estado vacío y botón para limpiar
      await tester.enterText(
        find.byKey(const Key('home_search_field')),
        'inexistente_xyz',
      );
      await tester.pumpAndSettle();
      expect(find.byType(HardwareCard), findsNothing);
      expect(find.text(HomeStrings.emptySearchTitle), findsOneWidget);

      await tester.tap(find.byKey(const Key('home_clear_filters_button')));
      await tester.pumpAndSettle();
      expect(find.byType(HardwareCard), findsNWidgets(21));
    },
  );
}

class _FakeDeviceHardwareProbe implements DeviceHardwareProbe {
  const _FakeDeviceHardwareProbe(this._details);
  final Map<ComponentId, HardwareProbeDetail> _details;

  @override
  Future<Map<ComponentId, HardwareProbeDetail>> probeAll() async => _details;
}

/// Provee el [HomeBloc] ya creado a todo el árbol.
class BlocProviderHost extends StatelessWidget {
  const BlocProviderHost({required this.bloc, required this.child, super.key});

  final HomeBloc bloc;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocProvider<HomeBloc>.value(value: bloc, child: child);
}
