import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/theme/app_theme.dart';
import 'package:hardware/features/accelerometer/presentation/widgets/interactive_demo_template.dart';

Widget _section(String key, {double height = 40}) => SizedBox(
  key: Key(key),
  height: height,
  child: Text(key, style: const TextStyle(fontSize: kMinFontSize)),
);

Widget _host(Widget child, {Size? size, double textScale = 1}) {
  return MaterialApp(
    theme: AppTheme.standard,
    home: MediaQuery(
      data: MediaQueryData(
        size: size ?? const Size(400, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: child,
    ),
  );
}

InteractiveDemoTemplate _full({VoidCallback? onBack}) =>
    InteractiveDemoTemplate(
      title: 'Demo',
      subscriptionActive: true,
      visualization: _section('viz'),
      explanation: _section('exp'),
      challenge: _section('chal'),
      frequencySelector: _section('freq'),
      codeInsight: _section('code'),
      curiosities: _section('cur'),
      onOpenTheory: () {},
      onBack: onBack,
    );

void main() {
  testWidgets('muestra las secciones en el orden definido (Req. 13.1)', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_full(), size: const Size(400, 2000)));
    final keys = ['viz', 'exp', 'chal', 'freq', 'code', 'cur'];
    final tops = [
      for (final k in keys) tester.getTopLeft(find.byKey(Key(k))).dy,
    ];
    for (var i = 1; i < tops.length; i++) {
      expect(tops[i], greaterThan(tops[i - 1]), reason: '${keys[i]} después');
    }
  });

  testWidgets('omite las secciones no proporcionadas (Req. 13.3)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        InteractiveDemoTemplate(
          title: 'Demo',
          visualization: _section('viz'),
          codeInsight: _section('code'),
        ),
      ),
    );
    expect(find.byKey(const Key('viz')), findsOneWidget);
    expect(find.byKey(const Key('code')), findsOneWidget);
    for (final k in ['exp', 'chal', 'freq', 'cur']) {
      expect(find.byKey(Key(k)), findsNothing);
    }
    expect(find.text('Suscripción activa'), findsNothing);
    expect(find.text('Suscripción inactiva'), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(const Key('code'))).dy,
      greaterThan(tester.getTopLeft(find.byKey(const Key('viz'))).dy),
    );
  });

  testWidgets('sin secciones no falla', (tester) async {
    await tester.pumpWidget(_host(const InteractiveDemoTemplate(title: 'X')));
    expect(tester.takeException(), isNull);
    expect(find.text('X'), findsOneWidget);
  });

  testWidgets('usa DemoScaffold: indicador, teoría y un único scroll', (
    tester,
  ) async {
    var theory = 0;
    await tester.pumpWidget(
      _host(
        InteractiveDemoTemplate(
          title: 'Demo',
          subscriptionActive: true,
          onOpenTheory: () => theory++,
          visualization: _section('viz'),
        ),
      ),
    );
    expect(find.text('Suscripción activa'), findsOneWidget);
    await tester.tap(find.text('Teoría'));
    expect(theory, 1);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('Escape invoca onBack (navegación por teclado, Req. 15.7)', (
    tester,
  ) async {
    var back = 0;
    await tester.pumpWidget(_host(_full(onBack: () => back++)));
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(back, 1);
  });

  testWidgets('Tab recorre los controles en orden de lectura', (tester) async {
    final focusA = FocusNode();
    final focusB = FocusNode();
    addTearDown(focusA.dispose);
    addTearDown(focusB.dispose);
    await tester.pumpWidget(
      _host(
        InteractiveDemoTemplate(
          title: 'Demo',
          visualization: TextButton(
            focusNode: focusA,
            onPressed: () {},
            child: const Text('uno'),
          ),
          challenge: TextButton(
            focusNode: focusB,
            onPressed: () {},
            child: const Text('dos'),
          ),
        ),
      ),
    );
    focusA.requestFocus();
    await tester.pump();
    expect(focusA.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focusB.hasFocus, isTrue);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('sin desbordamiento a 320 dp con escala $scale (Req. 13.5)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          InteractiveDemoTemplate(
            title: 'Demo con un título bastante largo',
            subscriptionActive: true,
            onOpenTheory: () {},
            visualization: _section('viz', height: 200),
            explanation: const Card(
              child: Text(
                'Un texto explicativo largo que debe ajustarse al ancho '
                'disponible sin provocar desbordamiento alguno.',
                style: TextStyle(fontSize: kMinFontSize),
              ),
            ),
            challenge: _section('chal', height: 150),
            frequencySelector: _section('freq'),
            codeInsight: _section('code'),
            curiosities: _section('cur'),
          ),
          size: const Size(320, 640),
          textScale: scale,
        ),
      );
      expect(tester.takeException(), isNull);
      final scroll = find.byType(SingleChildScrollView);
      await tester.drag(scroll, const Offset(0, -2000));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }
}
