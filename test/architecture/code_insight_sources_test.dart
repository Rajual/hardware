import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/presentation/learning/content/code_insights.dart';
import 'package:hardware/presentation/theory/theory_content.dart';

String _normalize(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

void main() {
  group('Fragmentos de código reales (Req. 6.5, 6.6)', () {
    test('hay al menos un fragmento', () {
      expect(kCodeInsights, isNotEmpty);
    });

    for (final insight in kCodeInsights) {
      test('fragmento "${insight.id}" aparece en ${insight.sourcePath}', () {
        final file = File(insight.sourcePath);
        expect(
          file.existsSync(),
          isTrue,
          reason: 'Fragmento "${insight.id}": no existe ${insight.sourcePath}',
        );
        final source = _normalize(file.readAsStringSync());
        final snippet = _normalize(insight.snippet);
        expect(snippet, isNotEmpty, reason: 'Fragmento "${insight.id}" vacío');
        expect(
          source.contains(snippet),
          isTrue,
          reason:
              'Fragmento "${insight.id}" no coincide con el código de '
              '${insight.sourcePath}',
        );
      });
    }

    test('los identificadores de fragmentos son únicos', () {
      final ids = kCodeInsights.map((i) => i.id).toList();
      expect(ids.toSet().length, ids.length);
    });
  });

  group('Temas teóricos de las demos interactivas (Req. 6.7)', () {
    const demos = [
      ComponentId.accelerometer,
      ComponentId.gps,
      ComponentId.lightSensor,
    ];
    const expectedTopic = {
      ComponentId.accelerometer: 'accelerometer',
      ComponentId.gps: 'gps',
      ComponentId.lightSensor: 'light_sensor',
    };

    for (final demo in demos) {
      test('${demo.name} resuelve un tema no genérico', () {
        final topic = topicForDemo(demo);
        expect(topic.id, isNot('best_practices'), reason: demo.name);
        expect(topic.id, expectedTopic[demo], reason: demo.name);
      });
    }

    test('cada fragmento tiene un tema teórico propio', () {
      for (final insight in kCodeInsights) {
        expect(
          topicForDemo(insight.relatedDemo).id,
          isNot('best_practices'),
          reason: 'Fragmento "${insight.id}" sin tema teórico',
        );
      }
    });
  });
}
