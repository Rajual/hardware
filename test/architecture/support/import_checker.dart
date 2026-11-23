import 'dart:io';

/// Tipo de zona o capa a la que pertenece un archivo.
enum ZoneKind {
  kernel,
  featureDomain,
  featureData,
  featurePresentation,
  featureManifest,
  featureTheory,
  featurePlatform,
  featureTest,
  featureOther,
  catalog,
  app,
  legacyDomain,
  legacyData,
  legacyPresentation,
  legacyApp,
  testArchitecture,
  testSupportShared,
  testOther,
  tool,
  other,
}

/// Representación en memoria de un archivo de código y sus imports.
class SourceFile {
  const SourceFile(this.path, this.imports);

  /// Ruta normalizada desde la raíz del proyecto (usando `/`).
  final String path;

  /// URIs de las directivas `import` y `export`.
  final List<String> imports;
}

/// Violación de una regla de arquitectura.
class Violation {
  const Violation({
    required this.file,
    required this.uri,
    required this.rule,
    required this.reason,
  });

  final String file;
  final String uri;
  final String rule;
  final String reason;

  @override
  String toString() => '[$rule] $file: "$uri" ($reason)';
}

/// Política de importaciones.
class ImportPolicy {
  const ImportPolicy({
    required this.featureIds,
    required this.migratedFeatures,
    this.pluginPackages = const [
      'audioplayers',
      'battery_plus',
      'camera',
      'connectivity_plus',
      'ffi',
      'flutter_blue_plus',
      'geolocator',
      'image_picker',
      'jni',
      'jni_flutter',
      'local_auth',
      'network_info_plus',
      'nfc_manager',
      'path_provider',
      'permission_handler',
      'record',
      'sensors_plus',
      'vibration',
      'http',
    ],
    this.kernelPluginAllowlist = const [
      'lib/core/permissions/real_permission_gateway.dart',
      'lib/core/permissions/permission_mapping.dart',
      'lib/core/sensor_stream/sensor_stream_adapter.dart',
      'lib/core/feature/feature_manifest.dart',
      'lib/data/permissions/real_permission_gateway.dart',
      'lib/data/permissions/permission_mapping.dart',
      'lib/data/sensors/sensor_stream_adapter.dart',
      'lib/shared/permissions/real_permission_gateway.dart',
      'lib/shared/permissions/permission_mapping.dart',
      'lib/shared/sensor_stream/sensor_stream_adapter.dart',
      'lib/shared/feature/feature_manifest.dart',
      'lib/app/demo_data_deleters.dart',
    ],
    this.legacyRemoved = false,
  });

  final List<String> featureIds;
  final Set<String> migratedFeatures;
  final List<String> pluginPackages;
  final List<String> kernelPluginAllowlist;
  final bool legacyRemoved;
}

final _importRe = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

/// Extrae todos los imports y exports de un archivo Dart en disco.
SourceFile parseSourceFile(String rootRelativePath, String content) {
  final imports = <String>[];
  for (final m in _importRe.allMatches(content)) {
    imports.add(m.group(1)!);
  }
  return SourceFile(rootRelativePath.replaceAll('\\', '/'), imports);
}

/// Lee recursivamente los archivos `.dart` de un directorio.
List<SourceFile> scanDirectory(String dirPath) {
  final dir = Directory(dirPath);
  if (!dir.existsSync()) return const [];
  final result = <SourceFile>[];
  for (final entity in dir.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final normalized = entity.path.replaceAll('\\', '/');
    result.add(parseSourceFile(normalized, entity.readAsStringSync()));
  }
  return result;
}

/// Determina a qué zona pertenece un archivo dado su path relativo normalizado.
ZoneKind zoneOf(String path, ImportPolicy policy) {
  if (path.startsWith('lib/core/') || path.startsWith('lib/shared/')) {
    return ZoneKind.kernel;
  }
  if (path == 'lib/app/features_catalog.dart') return ZoneKind.catalog;
  if (path.startsWith('lib/app/')) return ZoneKind.app;

  if (path.startsWith('lib/features/')) {
    final parts = path.split('/');
    if (parts.length == 4 && parts[3].endsWith('_feature.dart')) {
      return ZoneKind.featureManifest;
    }
    if (parts.length >= 3) {
      final sub = parts[2];
      if (sub == 'domain') return ZoneKind.featureDomain;
      if (sub == 'data') return ZoneKind.featureData;
      if (sub == 'presentation') return ZoneKind.featurePresentation;
      if (sub == 'theory') return ZoneKind.featureTheory;
      if (sub == 'platform') return ZoneKind.featurePlatform;
      if (sub == 'test') return ZoneKind.featureTest;
      if (parts.length >= 4) {
        final sub2 = parts[3];
        if (sub2 == 'domain') return ZoneKind.featureDomain;
        if (sub2 == 'data') return ZoneKind.featureData;
        if (sub2 == 'presentation') return ZoneKind.featurePresentation;
        if (sub2 == 'theory') return ZoneKind.featureTheory;
        if (sub2 == 'platform') return ZoneKind.featurePlatform;
        if (sub2 == 'test') return ZoneKind.featureTest;
      }
    }
    return ZoneKind.featureOther;
  }

  if (path.startsWith('lib/domain/')) return ZoneKind.legacyDomain;
  if (path.startsWith('lib/data/')) return ZoneKind.legacyData;
  if (path.startsWith('lib/presentation/')) return ZoneKind.legacyPresentation;

  if (path.startsWith('test/architecture/')) return ZoneKind.testArchitecture;
  if (path.startsWith('test/support/shared/')) return ZoneKind.testSupportShared;
  if (path.startsWith('test/')) return ZoneKind.testOther;
  if (path.startsWith('tool/')) return ZoneKind.tool;

  return ZoneKind.other;
}

/// Extrae el ID del feature si el path pertenece a `lib/features/<id>/`.
String? featureIdFromPath(String path) {
  final m = RegExp(r'^lib/features/([^/]+)/').firstMatch(path);
  return m?.group(1);
}

/// Extrae el ID del feature si la URI apunta a `lib/features/<id>/` o `package:hardware/features/<id>/`.
String? featureIdFromUri(String fromPath, String uri) {
  if (uri.startsWith('package:hardware/features/')) {
    final parts = uri.substring('package:hardware/features/'.length).split('/');
    return parts.isNotEmpty ? parts.first : null;
  }
  if (uri.contains('/features/')) {
    final m = RegExp(r'(?:^|/)features/([^/]+)/').firstMatch(uri);
    return m?.group(1);
  }
  return null;
}

bool _isPlugin(String uri, List<String> plugins) =>
    plugins.any((p) => uri.startsWith('package:$p/'));

/// Valida todas las reglas arquitectónicas sobre la lista de archivos.
List<Violation> checkImports(List<SourceFile> files, ImportPolicy policy) {
  final violations = <Violation>[];

  for (final file in files) {
    final zone = zoneOf(file.path, policy);
    final thisFeatureId = featureIdFromPath(file.path);

    for (final uri in file.imports) {
      final targetFeatureId = featureIdFromUri(file.path, uri);

      // R0: En lib/ solo existen lib/main.dart, lib/app/, lib/core/ y lib/features/
      if (file.path.startsWith('lib/') &&
          file.path != 'lib/main.dart' &&
          !file.path.startsWith('lib/app/') &&
          !file.path.startsWith('lib/core/') &&
          !file.path.startsWith('lib/features/')) {
        violations.add(
          Violation(
            file: file.path,
            uri: uri,
            rule: 'R0',
            reason: 'Solo existen las carpetas app, core y features en lib/',
          ),
        );
      }

      // R3.3: lib/core y lib/shared nunca importan lib/features
      if (zone == ZoneKind.kernel && targetFeatureId != null) {
        violations.add(
          Violation(
            file: file.path,
            uri: uri,
            rule: 'R3.3',
            reason: 'El kernel no puede importar features',
          ),
        );
      }

      // R3.4: En lib/core/, los widgets de UI (material/cupertino) solo viven en lib/core/design_system/
      if (file.path.startsWith('lib/core/') &&
          !file.path.startsWith('lib/core/design_system/') &&
          (uri == 'package:flutter/material.dart' ||
              uri == 'package:flutter/cupertino.dart')) {
        violations.add(
          Violation(
            file: file.path,
            uri: uri,
            rule: 'R3.4',
            reason:
                'En lib/core/, los componentes UI (material/cupertino) solo pueden vivir en lib/core/design_system/',
          ),
        );
      }

      // R4.1: Un feature no importa a otro feature
      if (thisFeatureId != null && targetFeatureId != null && thisFeatureId != targetFeatureId) {
        violations.add(
          Violation(
            file: file.path,
            uri: uri,
            rule: 'R4.1',
            reason: 'El feature "$thisFeatureId" no puede importar el feature "$targetFeatureId"',
          ),
        );
      }

      // R4.3: Un feature no importa lib/app/
      if (thisFeatureId != null) {
        if (uri.startsWith('package:hardware/app/') || uri.contains('/app/')) {
          violations.add(
            Violation(
              file: file.path,
              uri: uri,
              rule: 'R4.3',
              reason: 'Un feature no puede importar lib/app/',
            ),
          );
        }
      }

      // R6.1: Fuera de lib/features, solo catalog, pruebas y shims transitorios pueden importar features
      if (thisFeatureId == null && targetFeatureId != null) {
        final isAppFeature = targetFeatureId == 'home' ||
            targetFeatureId == 'permissions_debug';
        final isAppRouterAllowed = zone == ZoneKind.app && isAppFeature;
        final isLegacyShim = !policy.legacyRemoved &&
            (zone == ZoneKind.legacyDomain ||
                zone == ZoneKind.legacyData ||
                zone == ZoneKind.legacyPresentation ||
                zone == ZoneKind.legacyApp);
        final isAllowed = isLegacyShim ||
            isAppRouterAllowed ||
            zone == ZoneKind.catalog ||
            zone == ZoneKind.testArchitecture ||
            zone == ZoneKind.testOther ||
            zone == ZoneKind.tool;
        if (!isAllowed) {
          violations.add(
            Violation(
              file: file.path,
              uri: uri,
              rule: 'R6.1',
              reason: 'Solo features_catalog.dart y pruebas pueden importar features',
            ),
          );
        }
      }

      // R2.5: En un feature, domain no importa data ni presentation; data no importa presentation
      if (zone == ZoneKind.featureDomain) {
        if (uri.contains('/data/') || uri.contains('/presentation/')) {
          violations.add(
            Violation(
              file: file.path,
              uri: uri,
              rule: 'R2.5',
              reason: 'El dominio de un feature no puede importar data ni presentation',
            ),
          );
        }
        if (uri.startsWith('dart:io') || uri.startsWith('dart:ui') || uri.startsWith('package:flutter/')) {
          violations.add(
            Violation(
              file: file.path,
              uri: uri,
              rule: 'R2.6',
              reason: 'El dominio de un feature debe ser Dart puro',
            ),
          );
        }
      }
      if (zone == ZoneKind.featureData) {
        if (uri.contains('/presentation/')) {
          violations.add(
            Violation(
              file: file.path,
              uri: uri,
              rule: 'R2.5',
              reason: 'La capa data de un feature no puede importar presentation',
            ),
          );
        }
      }

      // R2.7: Plugins de hardware solo permitidos en features/*/data/ o en kernelPluginAllowlist
      if (_isPlugin(uri, policy.pluginPackages)) {
        final isData = zone == ZoneKind.featureData || zone == ZoneKind.legacyData;
        final isKernelAllowed = policy.kernelPluginAllowlist.contains(file.path);
        final isTest = zone == ZoneKind.featureTest ||
            zone == ZoneKind.testArchitecture ||
            zone == ZoneKind.testSupportShared ||
            zone == ZoneKind.testOther;

        if (!isData && !isKernelAllowed && !isTest) {
          violations.add(
            Violation(
              file: file.path,
              uri: uri,
              rule: 'R2.7',
              reason: 'Plugins de hardware solo permitidos en data o allowlist',
            ),
          );
        }
      }

      // R9.5: get_it solo en manifest, data o kernel
      if (uri.startsWith('package:get_it/')) {
        final isAllowed = zone == ZoneKind.catalog ||
            zone == ZoneKind.featureManifest ||
            zone == ZoneKind.featureData ||
            zone == ZoneKind.kernel ||
            zone == ZoneKind.app ||
            zone == ZoneKind.legacyApp ||
            zone == ZoneKind.legacyData ||
            zone == ZoneKind.featureTest ||
            zone == ZoneKind.testOther ||
            zone == ZoneKind.testArchitecture;
        if (!isAllowed) {
          violations.add(
            Violation(
              file: file.path,
              uri: uri,
              rule: 'R9.5',
              reason: 'get_it no debe importarse en capas de presentación de features',
            ),
          );
        }
      }
    }
  }

  return violations;
}
