import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/components/demo_scaffold.dart';
import 'package:hardware/core/platform/demo_lifecycle.dart';

void main() {
  testWidgets('pausa, reanuda y muestra fallo con indicador inactivo', (
    tester,
  ) async {
    final coordinator = LifecycleCoordinator(attach: false);
    var active = true;
    var pauses = 0;
    var failResume = false;

    await tester.pumpWidget(
      MaterialApp(
        home: DemoScaffold(
          title: 'Demo',
          subscriptionActive: true,
          body: const SizedBox(),
          lifecycle: DemoLifecycleBinding(
            coordinator: coordinator,
            name: 'Demo',
            isActive: () => active,
            onPause: () {
              pauses++;
              active = false;
            },
            onResume: () {
              if (failResume) throw StateError('permiso revocado');
              active = true;
            },
          ),
        ),
      ),
    );
    expect(coordinator.subscriptions, hasLength(1));

    await coordinator.pauseAll();
    expect(pauses, 1);
    await coordinator.resumeAll();
    expect(active, isTrue);

    failResume = true;
    await coordinator.pauseAll();
    await coordinator.resumeAll();
    await tester.pump();
    expect(find.textContaining('permiso revocado'), findsOneWidget);
    expect(find.text(DemoScaffoldStrings.subscriptionInactive), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    expect(coordinator.subscriptions, isEmpty);
    await coordinator.dispose();
  });
}
