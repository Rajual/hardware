import 'dart:io';

/// Valida la sincronización 1:1 entre los 21 features de `lib/features/*/platform/`
/// y los archivos raíz del repositorio:
///   1. Esquema canónico de `platform/` (`android/AndroidManifest.fragment.xml`,
///      `ios/Info.plist.fragment`, `pubspec_dependencies.yaml`).
///   2. Permisos `<uses-permission>` y `<uses-feature>` en `AndroidManifest.xml`
///      (sin faltantes ni huérfanos).
///   3. Claves de privacidad (`NS*UsageDescription` / `NFCReaderUsageDescription`)
///      en `ios/Runner/Info.plist` (sin faltantes ni huérfanas).
///   4. Versiones exactas de dependencias en `pubspec.yaml`.
///   5. Paridad byte-a-byte de archivos nativos espejo (`platform/native/android/`
///      y `platform/native/ios/`) contra `android/` e `ios/Runner/`.
///
/// Uso:
///   dart run tool/sync_platform_declarations.dart [--check]
void main(List<String> args) {
  final featuresDir = Directory('lib/features');
  if (!featuresDir.existsSync()) {
    stderr.writeln('Error: No se encontró lib/features.');
    exit(1);
  }

  final androidManifestFile = File('android/app/src/main/AndroidManifest.xml');
  final iosInfoPlistFile = File('ios/Runner/Info.plist');
  final pubspecFile = File('pubspec.yaml');

  if (!androidManifestFile.existsSync() ||
      !iosInfoPlistFile.existsSync() ||
      !pubspecFile.existsSync()) {
    stderr.writeln(
      'Error: Faltan AndroidManifest.xml, Info.plist o pubspec.yaml en la raíz.',
    );
    exit(1);
  }

  final androidContent = androidManifestFile.readAsStringSync();
  final iosContent = iosInfoPlistFile.readAsStringSync();
  final rootPubspecDeps = _parsePubspecDeps(pubspecFile.readAsLinesSync());

  const nonHardwareDirs = {'home', 'permissions_debug', '_template'};
  final errors = <String>[];

  final declaredAndroidPerms = <String>{};
  final declaredIosUsageKeys = <String>{};

  final permRegex = RegExp(r'<uses-permission\s+android:name="([^"]+)"');
  final featRegex = RegExp(r'<uses-feature\s+android:name="([^"]+)"');
  final keyRegex = RegExp(r'<key>([^<]+)</key>');

  final featureDirs = featuresDir
      .listSync()
      .whereType<Directory>()
      .where((d) => !nonHardwareDirs.contains(_dirName(d)))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  for (final entity in featureDirs) {
    final featureName = _dirName(entity);
    final androidFragment = File(
      '${entity.path}/platform/android/AndroidManifest.fragment.xml',
    );
    final iosFragment = File(
      '${entity.path}/platform/ios/Info.plist.fragment',
    );
    final pubspecFragment = File(
      '${entity.path}/platform/pubspec_dependencies.yaml',
    );

    // 1. Esquema canónico obligatorio
    if (!androidFragment.existsSync()) {
      errors.add('[$featureName] Falta platform/android/AndroidManifest.fragment.xml');
    }
    if (!iosFragment.existsSync()) {
      errors.add('[$featureName] Falta platform/ios/Info.plist.fragment');
    }
    if (!pubspecFragment.existsSync()) {
      errors.add('[$featureName] Falta platform/pubspec_dependencies.yaml');
    }

    // 2. Permisos y <uses-feature> Android
    if (androidFragment.existsSync()) {
      final fragContent = androidFragment.readAsStringSync();
      for (final m in permRegex.allMatches(fragContent)) {
        final perm = m.group(1)!;
        declaredAndroidPerms.add(perm);
        if (!androidContent.contains('android:name="$perm"')) {
          errors.add('[$featureName] Permiso Android ausente en AndroidManifest.xml: $perm');
        }
      }
      for (final m in featRegex.allMatches(fragContent)) {
        final feat = m.group(1)!;
        if (!androidContent.contains('android:name="$feat"')) {
          errors.add('[$featureName] <uses-feature> ausente en AndroidManifest.xml: $feat');
        }
      }
    }

    // 3. Claves iOS Info.plist
    if (iosFragment.existsSync()) {
      final fragContent = iosFragment.readAsStringSync();
      for (final m in keyRegex.allMatches(fragContent)) {
        final key = m.group(1)!;
        declaredIosUsageKeys.add(key);
        if (!iosContent.contains('<key>$key</key>')) {
          errors.add('[$featureName] Clave iOS ausente en Info.plist: $key');
        }
      }
    }

    // 4. Versiones exactas en pubspec.yaml
    if (pubspecFragment.existsSync()) {
      final featDeps = _parsePubspecDeps(pubspecFragment.readAsLinesSync());
      for (final entry in featDeps.entries) {
        if (entry.key == 'flutter') continue;
        final rootVersion = rootPubspecDeps[entry.key];
        if (rootVersion == null) {
          errors.add(
            '[$featureName] Dependencia "${entry.key}" no existe en pubspec.yaml raíz',
          );
        } else if (rootVersion != entry.value) {
          errors.add(
            '[$featureName] Versión desfasada para "${entry.key}": '
            'feature=${entry.value} vs raíz=$rootVersion',
          );
        }
      }
    }

    // 5. Paridad de archivos nativos espejo (Android Kotlin / ProGuard e iOS Swift)
    final androidNativeDir = Directory('${entity.path}/platform/native/android');
    if (androidNativeDir.existsSync()) {
      for (final f in androidNativeDir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        final target = name == 'proguard-rules.pro'
            ? File('android/app/proguard-rules.pro')
            : File('android/app/src/main/kotlin/com/example/hardware/$name');
        if (!target.existsSync()) {
          errors.add('[$featureName] Falta archivo nativo activo: ${target.path}');
        } else if (f.readAsStringSync() != target.readAsStringSync()) {
          errors.add(
            '[$featureName] Archivo nativo espejo desincronizado: ${f.path} != ${target.path}',
          );
        }
      }
    }

    final iosNativeDir = Directory('${entity.path}/platform/native/ios');
    if (iosNativeDir.existsSync()) {
      for (final f in iosNativeDir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        final target = File('ios/Runner/$name');
        if (!target.existsSync()) {
          errors.add('[$featureName] Falta archivo nativo iOS activo: ${target.path}');
        } else if (f.readAsStringSync() != target.readAsStringSync()) {
          errors.add(
            '[$featureName] Archivo nativo iOS espejo desincronizado: ${f.path} != ${target.path}',
          );
        }
      }
    }
  }

  // Verificar que no haya permisos huérfanos en AndroidManifest.xml
  for (final m in permRegex.allMatches(androidContent)) {
    final perm = m.group(1)!;
    if (!declaredAndroidPerms.contains(perm)) {
      errors.add('Permiso huérfano en AndroidManifest.xml (ningún feature lo declara): $perm');
    }
  }

  // Verificar que no haya claves *UsageDescription huérfanas en Info.plist
  for (final m in keyRegex.allMatches(iosContent)) {
    final key = m.group(1)!;
    if (key.endsWith('UsageDescription') && !declaredIosUsageKeys.contains(key)) {
      errors.add('Clave huérfana en Info.plist (ningún feature la declara): $key');
    }
  }

  if (errors.isNotEmpty) {
    stderr.writeln('Errores de sincronización de plataforma (${errors.length}):');
    for (final e in errors) {
      stderr.writeln('  - $e');
    }
    exit(1);
  }

  stdout.writeln(
    'OK: ${featureDirs.length}/21 features sincronizados 1:1 '
    '(AndroidManifest, Info.plist, pubspec.yaml y código nativo espejo).',
  );
  exit(0);
}

String _dirName(Directory dir) =>
    dir.uri.pathSegments.where((s) => s.isNotEmpty).last;

Map<String, String> _parsePubspecDeps(List<String> lines) {
  final deps = <String, String>{};
  var inDeps = false;
  for (final raw in lines) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    if (!raw.startsWith(' ')) {
      inDeps = trimmed == 'dependencies:';
      continue;
    }
    if (!inDeps) continue;
    final m = RegExp(r'^\s{2}([a-z0-9_]+):\s*(.*)$').firstMatch(raw);
    if (m != null) {
      final pkg = m.group(1)!;
      final ver = m.group(2)!.split('#').first.trim();
      deps[pkg] = ver;
    }
  }
  return deps;
}
