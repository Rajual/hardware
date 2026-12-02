import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/components/demo_scaffold.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';

void main() {
  Widget host(Widget child) =>
      MaterialApp(theme: AppTheme.standard, home: child);

  testWidgets('muestra el indicador de suscripción activa y acceso a teoría', (
    tester,
  ) async {
    var theory = 0;
    await tester.pumpWidget(
      host(
        DemoScaffold(
          title: 'Demo',
          body: const SizedBox(),
          subscriptionActive: true,
          onOpenTheory: () => theory++,
        ),
      ),
    );
    expect(find.text('Suscripción activa'), findsOneWidget);
    expect(find.text('Simulado'), findsNothing);
    await tester.tap(find.text('Teoría'));
    expect(theory, 1);
  });

  testWidgets('indicador inactivo y sin indicador cuando es nulo', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const DemoScaffold(
          title: 'Demo',
          body: SizedBox(),
          subscriptionActive: false,
        ),
      ),
    );
    expect(find.text('Suscripción inactiva'), findsOneWidget);

    await tester.pumpWidget(
      host(const DemoScaffold(title: 'Demo', body: SizedBox())),
    );
    expect(find.text('Suscripción activa'), findsNothing);
    expect(find.text('Suscripción inactiva'), findsNothing);
  });

  testWidgets('Escape vuelve y dispose libera recursos', (tester) async {
    var disposed = 0;
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DemoScaffold(
                    title: 'Demo',
                    body: const SizedBox(),
                    onDispose: () => disposed++,
                  ),
                ),
              ),
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Demo'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Demo'), findsNothing);
    expect(disposed, 1);
  });
}
