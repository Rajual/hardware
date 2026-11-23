import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/routes.dart';
import 'package:hardware/core/platform/platform_selector.dart';
import 'package:hardware/core/platform/support_matrix.dart';
import 'package:hardware/features/home/presentation/home_strings.dart';

void main() {
  final baselineRaw =
      File('test/architecture/baseline/behavior_baseline.json').readAsStringSync();
  final baseline = jsonDecode(baselineRaw) as Map<String, dynamic>;

  group('Behavior Baseline Snapshot', () {
    test('homeOrder coincide con la línea base', () {
      final expected = (baseline['homeOrder'] as List<dynamic>).cast<String>();
      final actual = homeOrder.map((e) => e.name).toList();
      expect(actual, expected);
    });

    test('rutas de demo coinciden con la línea base', () {
      final routes = (baseline['routes'] as Map<String, dynamic>).cast<String, String>();
      for (final id in ComponentId.values) {
        expect(demoPath(id), routes[id.name], reason: 'Ruta de ${id.name}');
      }
    });

    test('matriz de soporte coincide con la línea base', () {
      final matrix = baseline['supportMatrix'] as Map<String, dynamic>;
      for (final id in ComponentId.values) {
        final platformMap = matrix[id.name] as Map<String, dynamic>;
        for (final platform in AppPlatform.values) {
          final expectedAvail = platformMap[platform.name];
          final actualAvail = supportMatrix[id]?[platform]?.name;
          expect(actualAvail, expectedAvail, reason: '${id.name} en ${platform.name}');
        }
      }
    });
  });
}
