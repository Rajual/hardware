import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/app/features_catalog.dart';
import 'package:hardware/core/foundation/component_id.dart';

void main() {
  // Feature: native-hardware-showcase-app, Property 28: Contenido de los temas teóricos
  // Iteración exhaustiva sobre los temas teóricos provistos por cada feature.
  // Validates: Requirements 17.2
  group('Property 28: Contenido de los temas teóricos por feature', () {
    test('cada uno de los 21 features provee al menos un tema teórico con IDs únicos', () {
      for (final manifest in featuresCatalog) {
        expect(
          manifest.theoryTopics,
          isNotEmpty,
          reason: 'El feature ${manifest.featureId} debe declarar su propia teoría',
        );
        final primarySetup = manifest.theoryTopics.first.nativeSetup;
        expect(
          primarySetup,
          isNotNull,
          reason:
              'El tema principal de ${manifest.featureId} debe declarar NativeSetupSpec',
        );
        for (final keyFile in primarySetup!.keyFiles) {
          expect(
            File(keyFile).existsSync(),
            isTrue,
            reason:
                'Archivo clave inexistente en ${manifest.featureId}: $keyFile',
          );
        }
      }
      final topics = catalogTheoryTopics;
      expect(topics.length, greaterThanOrEqualTo(21));
      expect(topics.map((t) => t.id).toSet().length, topics.length);
    });

    for (final topic in catalogTheoryTopics) {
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
