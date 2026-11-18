import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/theme/app_theme.dart';
import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/entities/learning/failure_explanation.dart';
import 'package:hardware/domain/entities/learning/interpretation.dart';
import 'package:hardware/domain/entities/learning/sample_window.dart';
import 'package:hardware/presentation/learning/content/code_insights.dart';
import 'package:hardware/presentation/learning/content/learning_texts.dart';
import 'package:hardware/presentation/learning/theme/viz_palette.dart';
import 'package:hardware/presentation/learning/widgets/challenge_card.dart';
import 'package:hardware/presentation/learning/widgets/code_insight_card.dart';
import 'package:hardware/presentation/learning/widgets/explanation_panel.dart';
import 'package:hardware/presentation/learning/widgets/failure_explainer.dart';
import 'package:hardware/presentation/learning/widgets/legend.dart';
import 'package:hardware/presentation/learning/widgets/live_chart.dart';

Widget _host(Widget child, {double width = 400, double scale = 1}) {
  return MaterialApp(
    theme: AppTheme.standard,
    home: MediaQuery(
      data: MediaQueryData(
        size: Size(width, 900),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
}

/// Todos los textos visibles deben usar al menos [kMinFontSize].
void _expectMinFont(WidgetTester tester) {
  final rich = tester.widgetList<RichText>(find.byType(RichText));
  for (final r in rich) {
    final plain = r.text.toPlainText();
    if (plain.trim().isEmpty) continue;
    final size = r.text.style?.fontSize;
    expect(
      size == null || size >= kMinFontSize,
      isTrue,
      reason: 'Texto "$plain" con fuente $size',
    );
  }
}

/// Todo control pulsable debe medir al menos 48 x 48 dp.
void _expectTouchTargets(WidgetTester tester, Finder buttons) {
  for (final e in buttons.evaluate()) {
    final size = tester.getSize(find.byWidget(e.widget));
    expect(size.width, greaterThanOrEqualTo(48), reason: '${e.widget.key}');
    expect(size.height, greaterThanOrEqualTo(48), reason: '${e.widget.key}');
  }
}

SampleWindow<List<double>> _window(int n) {
  var w = const SampleWindow<List<double>>.empty();
  final t0 = DateTime(2024);
  for (var i = 0; i < n; i++) {
    w = w.append([
      i.toDouble(),
      -i.toDouble(),
      9.8,
    ], t0.add(Duration(milliseconds: i * 100)));
  }
  return w;
}

void main() {
  group('LiveChart y Legend', () {
    testWidgets('usa RepaintBoundary, leyenda y semántica con resumen', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          LiveChart(
            window: _window(5),
            seriesLabels: const ['X', 'Y', 'Z'],
            minY: -20,
            maxY: 20,
            title: 'Aceleración',
            unit: 'm/s²',
          ),
        ),
      );
      expect(
        find.descendant(
          of: find.byType(LiveChart),
          matching: find.byType(RepaintBoundary),
        ),
        findsWidgets,
      );
      expect(find.byType(CustomPaint), findsWidgets);
      for (final l in ['X', 'Y', 'Z']) {
        expect(find.text(l), findsOneWidget);
      }
      expect(
        find.bySemanticsLabel(RegExp(r'^Aceleración: X .*Y .*Z .*')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('X, línea continua'), findsOneWidget);
      expect(find.bySemanticsLabel('Y, línea discontinua'), findsOneWidget);
      expect(find.bySemanticsLabel('Z, línea punteada'), findsOneWidget);
      _expectMinFont(tester);
      handle.dispose();
    });

    testWidgets('estado vacío anuncia "Sin datos"', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          const LiveChart(
            window: SampleWindow<List<double>>.empty(),
            seriesLabels: ['X'],
            minY: 0,
            maxY: 1,
            title: 'Luz',
          ),
        ),
      );
      expect(
        find.bySemanticsLabel('Luz: ${LearningTexts.noData}'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('Legend distingue series por patrón además del color', (
      tester,
    ) async {
      final palette = VizPalette.of(Brightness.light);
      await tester.pumpWidget(
        _host(Legend(labels: const ['A', 'B', 'C'], palette: palette)),
      );
      final patterns = {
        for (var i = 0; i < 3; i++) palette.styleFor(i).pattern,
      };
      expect(patterns.length, 3);
      _expectMinFont(tester);
    });

    testWidgets('sin desbordamiento a 320 dp y escala 2.0', (tester) async {
      await tester.pumpWidget(
        _host(
          LiveChart(
            window: _window(30),
            seriesLabels: const ['Eje X', 'Eje Y', 'Eje Z'],
            minY: -20,
            maxY: 20,
            title: 'Aceleración',
          ),
          width: 320,
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ExplanationPanel', () {
    testWidgets('sin datos muestra el texto de espera, unidad y rango', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const ExplanationPanel(component: ComponentId.accelerometer)),
      );
      expect(find.text(LearningTexts.whatAmISeeingTitle), findsOneWidget);
      expect(find.text(LearningTexts.waitingForData), findsOneWidget);
      expect(find.byKey(const Key('explanation_unit')), findsOneWidget);
      expect(find.byKey(const Key('explanation_range')), findsOneWidget);
      expect(find.byKey(const Key('explanation_unusual')), findsNothing);
      _expectMinFont(tester);
    });

    testWidgets('valor inusual añade aviso con icono y texto', (tester) async {
      await tester.pumpWidget(
        _host(
          const ExplanationPanel(
            component: ComponentId.accelerometer,
            interpretation: Interpretation(
              key: InterpretationKey.accelUnusual,
              values: [30, 0, 0],
              unusual: true,
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('explanation_unusual')), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      _expectMinFont(tester);
    });

    testWidgets('región en vivo con anuncio limitado a uno por segundo', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var now = DateTime(2024);
      Widget panel(Interpretation i) => _host(
        ExplanationPanel(
          component: ComponentId.lightSensor,
          interpretation: i,
          clock: () => now,
        ),
      );
      const dark = Interpretation(key: InterpretationKey.luxDark, values: [3]);
      const bright = Interpretation(
        key: InterpretationKey.luxBright,
        values: [20000],
      );
      await tester.pumpWidget(panel(dark));
      final darkText = LearningTexts.interpretation(
        dark.key,
        values: dark.values,
      );
      expect(find.bySemanticsLabel(darkText), findsOneWidget);

      // Dentro del mismo segundo el anuncio no cambia.
      now = now.add(const Duration(milliseconds: 200));
      await tester.pumpWidget(panel(bright));
      expect(find.bySemanticsLabel(darkText), findsOneWidget);

      // Pasado un segundo, el anuncio se actualiza.
      now = now.add(const Duration(seconds: 2));
      await tester.pumpWidget(
        panel(
          const Interpretation(
            key: InterpretationKey.luxBright,
            values: [30000],
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(
          LearningTexts.interpretation(bright.key, values: const [30000]),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('sin desbordamiento a 320 dp y escala 2.0', (tester) async {
      await tester.pumpWidget(
        _host(
          const ExplanationPanel(
            component: ComponentId.accelerometer,
            interpretation: Interpretation(
              key: InterpretationKey.accelUnusual,
              values: [30, 0, 0],
              unusual: true,
            ),
          ),
          width: 320,
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ChallengeCard', () {
    const steps = [StepKey.accelFlat, StepKey.accelTilt];

    Widget card(
      ChallengeProgress p, {
      bool withCallbacks = true,
      List<String>? log,
    }) => ChallengeCard(
      steps: steps,
      progress: p,
      onStart: withCallbacks ? () => log?.add('start') : null,
      onSkip: withCallbacks ? () => log?.add('skip') : null,
      onRetry: withCallbacks ? () => log?.add('retry') : null,
      onReset: withCallbacks ? () => log?.add('reset') : null,
    );

    const initial = ChallengeProgress(
      steps: [StepStatus.pending, StepStatus.pending],
    );

    testWidgets('estado inicial: pasos, Iniciar y objetivo de 48 dp', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(_host(card(initial, log: log)));
      expect(find.text(LearningTexts.challengeTitle), findsOneWidget);
      expect(
        find.textContaining(LearningTexts.stepInstruction(StepKey.accelFlat)),
        findsOneWidget,
      );
      expect(find.byKey(const Key('challenge_start')), findsOneWidget);
      expect(find.byKey(const Key('challenge_skip')), findsNothing);
      _expectTouchTargets(tester, find.byKey(const Key('challenge_start')));
      _expectMinFont(tester);
      await tester.tap(find.byKey(const Key('challenge_start')));
      expect(log, ['start']);
    });

    testWidgets('en curso: progreso semántico en porcentaje entero', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        _host(
          card(
            ChallengeProgress(
              steps: const [StepStatus.inProgress, StepStatus.pending],
              currentIndex: 0,
              currentProgress: 0.5,
              lastObservationAt: DateTime(2024),
            ),
            log: log,
          ),
        ),
      );
      // 0.5 de 2 pasos = 25 %.
      expect(
        find.bySemanticsLabel(RegExp(r'Progreso del reto')),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Progreso del reto')).value,
        '25 %',
      );
      expect(
        find.bySemanticsLabel(RegExp(r'^Paso 1 de 2: .*50 %')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('challenge_skip')), findsOneWidget);
      expect(find.byKey(const Key('challenge_reset')), findsOneWidget);
      expect(find.byKey(const Key('challenge_start')), findsNothing);
      _expectTouchTargets(
        tester,
        find.byWidgetPredicate((w) => w is ButtonStyleButton && w.key != null),
      );
      await tester.tap(find.byKey(const Key('challenge_skip')));
      await tester.tap(find.byKey(const Key('challenge_reset')));
      expect(log, ['skip', 'reset']);
      handle.dispose();
    });

    testWidgets('tiempo agotado: Reintentar y anuncio de cambio de estado', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        _host(
          card(
            ChallengeProgress(
              steps: const [StepStatus.timedOut, StepStatus.pending],
              currentIndex: 0,
              lastObservationAt: DateTime(2024),
            ),
            log: log,
          ),
        ),
      );
      expect(find.byKey(const Key('challenge_retry')), findsOneWidget);
      expect(find.byKey(const Key('challenge_skip')), findsOneWidget);
      expect(find.text(LearningTexts.stepTimedOut), findsOneWidget);
      expect(find.bySemanticsLabel(LearningTexts.stepTimedOut), findsOneWidget);
      await tester.tap(find.byKey(const Key('challenge_retry')));
      expect(log, ['retry']);
      handle.dispose();
    });

    testWidgets('completado: anuncia el reto completado al 100 %', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          card(
            ChallengeProgress(
              steps: const [StepStatus.completed, StepStatus.completed],
              lastObservationAt: DateTime(2024),
            ),
          ),
        ),
      );
      expect(find.text(LearningTexts.challengeCompleted), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Progreso del reto')).value,
        '100 %',
      );
      handle.dispose();
    });

    testWidgets('navegación por teclado activa Iniciar con Enter', (
      tester,
    ) async {
      final log = <String>[];
      await tester.pumpWidget(_host(card(initial, log: log)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(log, ['start']);
    });

    testWidgets('sin desbordamiento a 320 dp y escala 2.0', (tester) async {
      await tester.pumpWidget(
        _host(
          card(
            ChallengeProgress(
              steps: const [StepStatus.timedOut, StepStatus.pending],
              currentIndex: 0,
              lastObservationAt: DateTime(2024),
            ),
          ),
          width: 320,
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('CodeInsightCard', () {
    final insight = kCodeInsights.first;

    testWidgets('muestra origen, fragmento seleccionable y etiqueta', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var theory = 0;
      await tester.pumpWidget(
        _host(CodeInsightCard(insight: insight, onOpenTheory: () => theory++)),
      );
      expect(find.text(insight.sourcePath), findsOneWidget);
      expect(find.byType(SelectableText), findsOneWidget);
      expect(find.bySemanticsLabel(insight.summaryLabel), findsOneWidget);
      final scroll = tester.widget<SingleChildScrollView>(
        find.byKey(const Key('code_insight_scroll')),
      );
      expect(scroll.scrollDirection, Axis.horizontal);
      _expectMinFont(tester);
      _expectTouchTargets(tester, find.byKey(const Key('code_insight_theory')));
      await tester.tap(find.byKey(const Key('code_insight_theory')));
      expect(theory, 1);
      handle.dispose();
    });

    testWidgets('sin onOpenTheory oculta el botón', (tester) async {
      await tester.pumpWidget(_host(CodeInsightCard(insight: insight)));
      expect(find.text(LearningTexts.viewTheory), findsNothing);
    });

    testWidgets('sin desbordamiento a 320 dp y escala 2.0', (tester) async {
      await tester.pumpWidget(
        _host(
          CodeInsightCard(insight: insight, onOpenTheory: () {}),
          width: 320,
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('FailureExplainer', () {
    const explanation = FailureExplanation(
      cause: FailureCause.timeout,
      actions: [SuggestedAction.retry, SuggestedAction.openSettings],
    );

    testWidgets('muestra causa, reintento y ajustes con 48 dp', (tester) async {
      var retry = 0;
      var settings = 0;
      await tester.pumpWidget(
        _host(
          FailureExplainer(
            explanation: explanation,
            onRetry: () => retry++,
            onOpenSettings: () => settings++,
          ),
        ),
      );
      expect(
        find.text(LearningTexts.failureCause(FailureCause.timeout)),
        findsOneWidget,
      );
      _expectTouchTargets(tester, find.byKey(const Key('failure_retry')));
      _expectTouchTargets(
        tester,
        find.byKey(const Key('failure_open_settings')),
      );
      _expectMinFont(tester);
      await tester.tap(find.byKey(const Key('failure_retry')));
      await tester.tap(find.byKey(const Key('failure_open_settings')));
      expect(retry, 1);
      expect(settings, 1);
    });

    testWidgets('sin detalle no hay bloque técnico; sin acción no hay botón', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const FailureExplainer(
            explanation: FailureExplanation(
              cause: FailureCause.unsupported,
              actions: [SuggestedAction.none],
            ),
          ),
        ),
      );
      expect(find.byKey(const Key('failure_technical_detail')), findsNothing);
      expect(find.byKey(const Key('failure_retry')), findsNothing);
    });

    testWidgets('el detalle técnico está plegado y enmascarado', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const FailureExplainer(
            explanation: explanation,
            technicalDetail:
                'Fallo al conectar con 192.168.1.10 en AA:BB:CC:DD:EE:FF',
          ),
        ),
      );
      expect(find.byKey(const Key('failure_technical_text')), findsNothing);
      await tester.tap(find.text(LearningTexts.technicalDetail));
      await tester.pumpAndSettle();
      final text = tester
          .widget<SelectableText>(
            find.byKey(const Key('failure_technical_text')),
          )
          .data!;
      expect(text, isNot(contains('192.168.1.10')));
      expect(text, isNot(contains('AA:BB:CC:DD:EE:FF')));
    });

    testWidgets('sin desbordamiento a 320 dp y escala 2.0', (tester) async {
      await tester.pumpWidget(
        _host(
          FailureExplainer(
            explanation: explanation,
            technicalDetail: 'detalle',
            onRetry: () {},
            onOpenSettings: () {},
          ),
          width: 320,
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
