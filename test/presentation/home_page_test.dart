import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/platform/platform_selector.dart';
import 'package:hardware/core/theme/app_theme.dart';
import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/domain/entities/permission_state.dart';
import 'package:hardware/domain/rules/card_rules.dart';
import 'package:hardware/domain/services/permission_gateway.dart';
import 'package:hardware/presentation/home/bloc/home_bloc.dart';
import 'package:hardware/presentation/home/home_page.dart';
import 'package:hardware/presentation/home/home_strings.dart';
import 'package:hardware/presentation/home/widgets/hardware_card.dart';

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
    bloc = HomeBloc(platform: AppPlatform.android, permissions: gateway);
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
    final p = permissionFor(id);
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
