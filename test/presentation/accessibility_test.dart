import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/components/demo_scaffold.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
import 'package:hardware/features/home/domain/card_rules.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';
import 'package:hardware/features/home/presentation/home_strings.dart';
import 'package:hardware/features/home/presentation/widgets/hardware_card.dart';

/// Pruebas de widget de accesibilidad (Req. 18.1, 18.2, 18.6, 18.7, 18.8).
void main() {
  HardwareCardModel model(
    ComponentId id, {
    String? name,
    Availability availability = Availability.available,
    PermissionState permission = PermissionState.granted,
  }) => HardwareCardModel(
    id: id,
    name: name ?? componentName(id),
    availability: availability,
    permission: permission,
  );

  Widget host(Widget child) => MaterialApp(
    theme: AppTheme.standard,
    home: Scaffold(body: child),
  );

  testWidgets('la etiqueta semántica de cada tarjeta tiene ≤ 80 caracteres', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final cards = [
      for (final id in ComponentId.values)
        for (final a in Availability.values)
          model(id, availability: a, permission: PermissionState.denied),
      model(
        ComponentId.values.first,
        name: 'Un nombre de componente extremadamente largo ' * 4,
        availability: Availability.unsupported,
        permission: PermissionState.permanentlyDenied,
      ),
    ];
    for (final card in cards) {
      await tester.pumpWidget(host(HardwareCard(model: card, onTap: () {})));
      final label = tester
          .getSemantics(find.byKey(ValueKey('card_${card.id.name}')))
          .label;
      expect(label, isNotEmpty);
      expect(label.length, lessThanOrEqualTo(maxCardLabelLength));
      expect(label, cardLabel(card));
    }
    handle.dispose();
  });

  testWidgets('la tarjeta es un botón semántico con área ≥ 48×48', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final card = model(ComponentId.values.first);
    await tester.pumpWidget(host(HardwareCard(model: card, onTap: () {})));
    expect(
      tester.getSemantics(find.byKey(ValueKey('card_${card.id.name}'))),
      matchesSemantics(
        label: cardLabel(card),
        isButton: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
      ),
    );
    final size = tester.getSize(find.byKey(ValueKey('card_${card.id.name}')));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  testWidgets('Tab recorre las tarjetas en orden visual y Enter abre la '
      'tarjeta enfocada', (tester) async {
    final ids = ComponentId.values.take(3).toList();
    final opened = <ComponentId>[];
    await tester.pumpWidget(
      host(
        FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Column(
            children: [
              for (final id in ids)
                HardwareCard(model: model(id), onTap: () => opened.add(id)),
            ],
          ),
        ),
      ),
    );

    // Primera pulsación de Tab: primera tarjeta; Enter la abre.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    // Segunda y tercera: segunda y tercera tarjeta, en orden visual.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.numpadEnter);
    await tester.pump();

    expect(opened, ids);
  });

  testWidgets('Escape en una demo vuelve a la pantalla anterior', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.standard,
        home: Builder(
          builder: (context) => Scaffold(
            body: HardwareCard(
              model: model(ComponentId.values.first),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      const DemoScaffold(title: 'Demo', body: SizedBox()),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Demo'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Demo'), findsNothing);
    expect(find.byType(HardwareCard), findsOneWidget);
  });
}
