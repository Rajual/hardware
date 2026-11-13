import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/domain/entities/component_id.dart';
import 'package:hardware/presentation/theory/theory_content.dart';

void main() {
  // Feature: native-hardware-showcase-app, Property 28: Contenido de los temas teóricos
  // Iteración exhaustiva sobre el conjunto finito de temas.
  // Validates: Requirements 17.2
  group('Property 28: Contenido de los temas teóricos', () {
    test('hay ocho temas con identificadores únicos', () {
      expect(theoryTopics, hasLength(8));
      expect(theoryTopics.map((t) => t.id).toSet(), hasLength(8));
    });

    for (final topic in theoryTopics) {
      test('tema "${topic.id}" cumple las restricciones de contenido', () {
        final words = topic.summary
            .trim()
            .split(RegExp(r'\s+'))
            .where((w) => w.isNotEmpty)
            .length;
        expect(words, inInclusiveRange(50, 150), reason: 'palabras: $words');

        final lines = topic.codeSnippet.trimRight().split('\n').length;
        expect(lines, inInclusiveRange(3, 30), reason: 'líneas: $lines');

        expect(ComponentId.values, contains(topic.relatedDemo));
      });
    }
  });
}
