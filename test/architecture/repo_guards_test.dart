import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/app/features_catalog.dart';
import 'package:hardware/core/foundation/component_id.dart';

import 'support/import_checker.dart';

void main() {
  // Lista de features migrados actualmente
  final migratedFeatures = featuresCatalog.map((m) => m.featureId).toSet();

  final policy = ImportPolicy(
    featureIds: ComponentId.values.map(featureIdOf).toList(),
    migratedFeatures: migratedFeatures,
    legacyRemoved: true,
  );

  test('Guardas arquitectónicas sobre el repositorio real', () {
    final files = [
      ...scanDirectory('lib'),
      ...scanDirectory('test'),
      ...scanDirectory('tool'),
    ];

    final violations = checkImports(files, policy);
    final report = violations.map((v) => v.toString()).join('\n');

    expect(violations, isEmpty, reason: 'Violaciones detectadas:\n$report');
  });

  test('featuresCatalog no tiene IDs ni featureIds duplicados', () {
    final ids = <ComponentId>{};
    final featureIds = <String>{};
    for (final m in featuresCatalog) {
      expect(ids.add(m.id), isTrue, reason: 'ComponentId duplicado: ${m.id}');
      expect(
        featureIds.add(m.featureId),
        isTrue,
        reason: 'featureId duplicado: ${m.featureId}',
      );
    }
  });
}
