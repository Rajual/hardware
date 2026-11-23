import 'dart:io';

/// Valida la portabilidad y el aislamiento vertical de cada uno de los 21 features
/// en `lib/features/`.
///
/// Comprueba:
/// 1. Estructura completa (domain, data, presentation, theory, platform, manifest, README).
/// 2. Cero importaciones cruzadas entre features (aislamiento vertical estricto).
/// 3. Pureza de la capa de dominio (sin Flutter, plugins ni presentación).
/// 4. Contención de plugins de hardware en data/.
void main() {
  final featuresDir = Directory('lib/features');
  if (!featuresDir.existsSync()) {
    stderr.writeln('Error: lib/features no existe.');
    exit(1);
  }

  // Features puramente de interfaz o visualización que no poseen servicios de datos independientes.
  const uiOnlyFeatures = {'multi_touch', 'input_peripherals', 'platform_views'};
  // Features de aplicación (pantallas principales) que no son sensores de hardware independientes.
  const appFeatures = {'home', 'permissions_debug'};

  final featureDirs = featuresDir
      .listSync()
      .whereType<Directory>()
      .where((d) => !d.uri.pathSegments.reversed.elementAt(1).startsWith('_'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  stdout.writeln('=== Comprobando portabilidad de ${featureDirs.length} features ===\n');

  var allPassed = true;
  final results = <String, List<String>>{};

  for (final dir in featureDirs) {
    final featureId = dir.uri.pathSegments.reversed.elementAt(1);
    final errors = <String>[];

    final isUiOnly = uiOnlyFeatures.contains(featureId);
    final isAppFeature = appFeatures.contains(featureId);

    // 1. Estructura de carpetas requerida (solo para features de sensores)
    if (!isAppFeature) {
      final requiredSubs = isUiOnly
          ? ['presentation', 'theory', 'platform']
          : ['domain', 'data', 'presentation', 'theory', 'platform'];

      for (final sub in requiredSubs) {
        final subDir = Directory('${dir.path}/$sub');
        if (!subDir.existsSync()) {
          errors.add('Falta subdirectorio: $sub/');
        }
      }

      // Archivos requeridos
      final manifest = File('${dir.path}/${featureId}_feature.dart');
      final readme = File('${dir.path}/README.md');
      if (!manifest.existsSync()) {
        errors.add('Falta manifiesto: ${featureId}_feature.dart');
      }
      if (!readme.existsSync()) {
        errors.add('Falta README: README.md');
      }
    }

    // 2. Análisis de archivos Dart en el feature
    final dartFiles = dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));

    for (final file in dartFiles) {
      final lines = file.readAsLinesSync();
      final relPath = file.path.replaceAll('\\', '/');

      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (!line.startsWith('import ') && !line.startsWith('export ')) continue;

        // Extraer URI
        final match = RegExp(r'''^(?:import|export)\s+['"]([^'"]+)['"]''').firstMatch(line);
        if (match == null) continue;
        final uri = match.group(1)!;

        // Regla: No cross-feature imports
        if (uri.contains('/features/')) {
          final targetFeature = uri.split('/features/')[1].split('/')[0];
          if (targetFeature != featureId) {
            errors.add('Import cruzado a feature "$targetFeature" en ${file.path}:${i + 1}');
          }
        }
        if (uri.startsWith('../') && uri.contains('/')) {
          final targetPath = Uri.parse(file.uri.toString()).resolve(uri).path;
          if (targetPath.contains('/features/')) {
            final targetFeature = targetPath.split('/features/')[1].split('/')[0];
            if (targetFeature != featureId) {
              errors.add('Import cruzado relativo a feature "$targetFeature" en ${file.path}:${i + 1}');
            }
          }
        }

        // Regla: Dominio puro
        if (relPath.contains('/domain/')) {
          if (uri.startsWith('package:flutter/') ||
              uri.startsWith('dart:ui') ||
              uri.contains('/presentation/') ||
              uri.contains('/data/')) {
            errors.add('Violación de dominio puro en ${file.path}:${i + 1} ($uri)');
          }
        }

        // Regla: Presentation no importa plugins de hardware
        if (relPath.contains('/presentation/')) {
          if (uri.startsWith('package:geolocator/') ||
              uri.startsWith('package:sensors_plus/') ||
              uri.startsWith('package:camera/') ||
              uri.startsWith('package:audioplayers/') ||
              uri.startsWith('package:record/') ||
              uri.startsWith('package:flutter_blue_plus/') ||
              uri.startsWith('package:nfc_manager/') ||
              uri.startsWith('package:local_auth/')) {
            errors.add('Plugin de hardware importado en capa de presentación: ${file.path}:${i + 1} ($uri)');
          }
        }
      }
    }

    if (errors.isEmpty) {
      stdout.writeln('  [OK] $featureId (portabilidad garantizada)');
    } else {
      allPassed = false;
      stdout.writeln('  [FAIL] $featureId:');
      for (final e in errors) {
        stdout.writeln('    - $e');
      }
    }
    results[featureId] = errors;
  }

  stdout.writeln('\n===========================================');
  if (allPassed) {
    stdout.writeln('ÉXITO: Todos los ${featureDirs.length} features son 100% portables e independientes.');
    exit(0);
  } else {
    stderr.writeln('FALLO: Uno o más features violan las reglas de portabilidad.');
    exit(1);
  }
}
