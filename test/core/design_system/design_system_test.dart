import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/design_system/design_system.dart';

void main() {
  group('DsSemanticColors WCAG contrast', () {
    test('paleta estándar cumple contraste mínimo >= 4.5:1 en todos los pares', () {
      expect(DsSemanticColors.standard.meetsContrast, isTrue);
    });

    test('paleta de alto contraste cumple contraste mínimo >= 7:1 en todos los pares', () {
      expect(DsSemanticColors.highContrastPalette.meetsContrast, isTrue);
    });

    test('AppTheme registra DsSemanticColors en modo estándar y alto contraste', () {
      expect(
        AppTheme.standard.extension<DsSemanticColors>(),
        DsSemanticColors.standard,
      );
      expect(
        AppTheme.highContrast.extension<DsSemanticColors>(),
        DsSemanticColors.highContrastPalette,
      );
    });
  });

  group('Átomos, Moléculas, Organismos y Templates', () {
    Widget host(Widget child, {bool highContrast = false}) => MaterialApp(
      theme: AppTheme.forMode(highContrast: highContrast),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

    testWidgets('DsActionButton cumple área táctil mínima >= 48x48 dp', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        host(
          DsActionButton(
            key: const Key('ds_btn'),
            label: 'Probar',
            icon: Icons.play_arrow,
            onPressed: () => tapped = true,
          ),
        ),
      );
      final size = tester.getSize(find.byKey(const Key('ds_btn')));
      expect(size.width, greaterThanOrEqualTo(DsSpacing.minTouchTarget));
      expect(size.height, greaterThanOrEqualTo(DsSpacing.minTouchTarget));

      await tester.tap(find.byKey(const Key('ds_btn')));
      expect(tapped, isTrue);
    });

    testWidgets(
      'átomos, moléculas y organismos renderizan sin overflow a 320 dp con escala 2.0',
      (tester) async {
        tester.view.physicalSize = const Size(320, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 1200),
              textScaler: TextScaler.linear(2.0),
            ),
            child: host(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const DsEyebrow(text: 'Diagnóstico'),
                  const DsBadge(label: 'Disponible', tone: DsTone.success),
                  const DsBanner(
                    title: 'Aviso',
                    message: 'Hardware presente pero desactivado.',
                    tone: DsTone.warning,
                  ),
                  const DsHeroReadout(value: '1013.2', unit: 'hPa'),
                  const DsAxisTriplet(x: '0.1', y: '0.2', z: '9.8', unit: 'm/s²'),
                  const DsMetricTile(label: 'Detecciones', value: '5'),
                  const DsKeyValueRow(label: 'Modelo', value: 'SM-A346M'),
                  const DsCodeBlock(
                    sourcePath: 'lib/core/example.dart',
                    code: 'final value = 42;\nprint(value);',
                  ),
                  DsChipSelector<String>(
                    label: 'Modo',
                    options: const ['A', 'B'],
                    selected: 'A',
                    labelOf: (v) => v,
                    onSelected: (_) {},
                  ),
                  const DsMissionChecklistCard(
                    title: 'Misiones',
                    missions: [
                      DsMissionItem(
                        title: 'Paso 1',
                        subtitle: 'Realiza la prueba',
                        done: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Disponible'), findsOneWidget);
        expect(find.text('1 / 1'), findsOneWidget);
      },
    );
  });
}
