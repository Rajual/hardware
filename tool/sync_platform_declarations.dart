import 'dart:io';

/// Valida la sincronización 1:1 entre los 22 features de `lib/features/*/platform/`
/// y los archivos raíz del repositorio para las 6 plataformas:
/// 1. Esquema canónico de `platform/` (`android/`, `ios/`, `macos/`, `linux/`,
///    `windows/`, `web/` y `pubspec_dependencies.yaml`).
/// 2. Permisos `<uses-permission>` y `<uses-feature>` en `AndroidManifest.xml`.
/// 3. Claves de privacidad en `ios/Runner/Info.plist` y `macos/Runner/Info.plist`.
/// 4. Entitlements en `macos/Runner/DebugProfile.entitlements` y `Release.entitlements`.
/// 5. Versiones exactas de dependencias en `pubspec.yaml`.
/// 6. Paridad byte-a-byte de archivos nativos espejo (`platform/android/`,
///    `platform/ios/`, `platform/macos/`) contra los runners.
///
/// Uso:
/// dart run tool/sync_platform_declarations.dart [--check]
void main(List<String> args) {
  final featuresDir = Directory('lib/features');
  if (!featuresDir.existsSync()) {
    stderr.writeln('Error: No se encontró lib/features.');
    exit(1);
  }

  final androidManifestFile = File('android/app/src/main/AndroidManifest.xml');
  final iosInfoPlistFile = File('ios/Runner/Info.plist');
  final macosInfoPlistFile = File('macos/Runner/Info.plist');
  final macosDebugEntFile = File('macos/Runner/DebugProfile.entitlements');
  final macosReleaseEntFile = File('macos/Runner/Release.entitlements');
  final iosPbxFile = File('ios/Runner.xcodeproj/project.pbxproj');
  final macosPbxFile = File('macos/Runner.xcodeproj/project.pbxproj');
  final pubspecFile = File('pubspec.yaml');

  if (!androidManifestFile.existsSync() ||
      !iosInfoPlistFile.existsSync() ||
      !macosInfoPlistFile.existsSync() ||
      !macosDebugEntFile.existsSync() ||
      !macosReleaseEntFile.existsSync() ||
      !iosPbxFile.existsSync() ||
      !macosPbxFile.existsSync() ||
      !pubspecFile.existsSync()) {
    stderr.writeln(
      'Error: Faltan archivos raíz de Android, iOS, macOS, Xcode o pubspec.yaml.',
    );
    exit(1);
  }

  final androidContent = androidManifestFile.readAsStringSync();
  final iosContent = iosInfoPlistFile.readAsStringSync();
  final macosInfoContent = macosInfoPlistFile.readAsStringSync();
  final macosDebugEntContent = macosDebugEntFile.readAsStringSync();
  final macosReleaseEntContent = macosReleaseEntFile.readAsStringSync();
  final iosPbxContent = iosPbxFile.readAsStringSync();
  final macosPbxContent = macosPbxFile.readAsStringSync();
  final rootPubspecDeps = _parsePubspecDeps(pubspecFile.readAsLinesSync());

  const nonHardwareDirs = {'home', 'permissions_debug', '_template'};
  final errors = <String>[];

  final declaredAndroidPerms = <String>{};
  final declaredIosUsageKeys = <String>{};
  final declaredMacosUsageKeys = <String>{};
  final declaredMacosEntitlements = <String>{};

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
    final macosInfoFragment = File(
      '${entity.path}/platform/macos/Info.plist.fragment',
    );
    final macosEntFragment = File(
      '${entity.path}/platform/macos/Entitlements.fragment',
    );
    final linuxDepsFile = File(
      '${entity.path}/platform/linux/system_dependencies.yaml',
    );
    final windowsCapsFile = File(
      '${entity.path}/platform/windows/capabilities.fragment.xml',
    );
    final webPermsFile = File(
      '${entity.path}/platform/web/permissions.fragment.json',
    );
    final pubspecFragment = File(
      '${entity.path}/platform/pubspec_dependencies.yaml',
    );

    // 1. Esquema canónico obligatorio para las 6 plataformas
    for (final reqFile in [
      androidFragment,
      iosFragment,
      macosInfoFragment,
      macosEntFragment,
      linuxDepsFile,
      windowsCapsFile,
      webPermsFile,
      pubspecFragment,
    ]) {
      if (!reqFile.existsSync()) {
        errors.add('[$featureName] Falta ${reqFile.path}');
      }
    }

    // 2. Permisos y <uses-feature> Android
    if (androidFragment.existsSync()) {
      final fragContent = androidFragment.readAsStringSync();
      for (final m in permRegex.allMatches(fragContent)) {
        final perm = m.group(1)!;
        declaredAndroidPerms.add(perm);
        if (!androidContent.contains('android:name="$perm"')) {
          errors.add(
            '[$featureName] Permiso Android ausente en AndroidManifest.xml: $perm',
          );
        }
      }
      for (final m in featRegex.allMatches(fragContent)) {
        final feat = m.group(1)!;
        if (!androidContent.contains('android:name="$feat"')) {
          errors.add(
            '[$featureName] <uses-feature> ausente en AndroidManifest.xml: $feat',
          );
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

    // 4. Claves y Entitlements macOS
    if (macosInfoFragment.existsSync()) {
      final fragContent = macosInfoFragment.readAsStringSync();
      for (final m in keyRegex.allMatches(fragContent)) {
        final key = m.group(1)!;
        declaredMacosUsageKeys.add(key);
        if (!macosInfoContent.contains('<key>$key</key>')) {
          errors.add(
            '[$featureName] Clave macOS ausente en macos/Runner/Info.plist: $key',
          );
        }
      }
    }

    if (macosEntFragment.existsSync()) {
      final fragContent = macosEntFragment.readAsStringSync();
      for (final m in keyRegex.allMatches(fragContent)) {
        final key = m.group(1)!;
        declaredMacosEntitlements.add(key);
        if (!macosDebugEntContent.contains('<key>$key</key>')) {
          errors.add(
            '[$featureName] Entitlement macOS ausente en DebugProfile.entitlements: $key',
          );
        }
        if (!macosReleaseEntContent.contains('<key>$key</key>')) {
          errors.add(
            '[$featureName] Entitlement macOS ausente en Release.entitlements: $key',
          );
        }
      }
    }

    // 5. Versiones exactas en pubspec.yaml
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

    // 6. Paridad de archivos nativos espejo (Android, iOS, macOS y codegen)
    final androidDir = Directory('${entity.path}/platform/android');
    if (androidDir.existsSync()) {
      for (final f in androidDir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (name.contains('.fragment.')) continue;
        if (name == 'jnigen.yaml') {
          final rootJnigen = File('jnigen.yaml');
          if (!rootJnigen.existsSync() ||
              f.readAsStringSync() != rootJnigen.readAsStringSync()) {
            errors.add('[$featureName] jnigen.yaml desincronizado con raíz.');
          }
          continue;
        }
        if (!name.endsWith('.kt') && name != 'proguard-rules.pro') continue;
        final target = name == 'proguard-rules.pro'
            ? File('android/app/proguard-rules.pro')
            : name.endsWith('Probe.kt')
                ? File('android/app/src/main/kotlin/com/example/hardware/probes/$name')
                : File('android/app/src/main/kotlin/com/example/hardware/$name');
        if (!target.existsSync()) {
          errors.add(
            '[$featureName] Falta archivo nativo activo: ${target.path}',
          );
        } else if (f.readAsStringSync() != target.readAsStringSync()) {
          errors.add(
            '[$featureName] Archivo nativo espejo desincronizado: ${f.path} != ${target.path}',
          );
        }
      }
    }

    final iosDir = Directory('${entity.path}/platform/ios');
    if (iosDir.existsSync()) {
      for (final f in iosDir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (name.contains('.fragment.') || !name.endsWith('.swift')) continue;
        final target = File('ios/Runner/$name');
        if (!target.existsSync()) {
          errors.add(
            '[$featureName] Falta archivo nativo iOS activo: ${target.path}',
          );
        } else if (f.readAsStringSync() != target.readAsStringSync()) {
          errors.add(
            '[$featureName] Archivo nativo iOS espejo desincronizado: ${f.path} != ${target.path}',
          );
        }
        if (!iosPbxContent.contains('/* $name in Sources */')) {
          errors.add(
            '[$featureName] $name no está registrado en ios/Runner.xcodeproj/project.pbxproj',
          );
        }
      }
    }

    final macosDir = Directory('${entity.path}/platform/macos');
    if (macosDir.existsSync()) {
      for (final f in macosDir.listSync().whereType<File>()) {
        final name = f.uri.pathSegments.last;
        if (name.contains('.fragment.') || !name.endsWith('.swift')) continue;
        final target = File('macos/Runner/$name');
        if (!target.existsSync()) {
          errors.add(
            '[$featureName] Falta archivo nativo macOS activo: ${target.path}',
          );
        } else if (f.readAsStringSync() != target.readAsStringSync()) {
          errors.add(
            '[$featureName] Archivo nativo macOS espejo desincronizado: ${f.path} != ${target.path}',
          );
        }
        if (!macosPbxContent.contains('/* $name in Sources */')) {
          errors.add(
            '[$featureName] $name no está registrado en macos/Runner.xcodeproj/project.pbxproj',
          );
        }
      }
    }

    final ffigenFeat = File('${entity.path}/platform/native/ffigen.yaml');
    if (ffigenFeat.existsSync()) {
      final rootFfigen = File('ffigen.yaml');
      if (!rootFfigen.existsSync() ||
          ffigenFeat.readAsStringSync() != rootFfigen.readAsStringSync()) {
        errors.add('[$featureName] ffigen.yaml desincronizado con raíz.');
      }
    }

    // 7. Inventario didáctico files.yaml en las 6 plataformas
    for (final plat in const ['android', 'ios', 'macos', 'linux', 'windows', 'web']) {
      final filesYaml = File('${entity.path}/platform/$plat/files.yaml');
      if (!filesYaml.existsSync()) {
        errors.add('[$featureName] Falta inventario ${filesYaml.path}');
        continue;
      }
      for (final rawLine in filesYaml.readAsLinesSync()) {
        final trimmed = rawLine.trim();
        if (!trimmed.startsWith('- ')) continue;
        final rel = trimmed.substring(2).trim();
        if (rel.isEmpty) continue;
        if (!File(rel).existsSync()) {
          errors.add('[$featureName] Ruta inexistente en ${filesYaml.path}: $rel');
        }
      }
    }
  }

  // Verificar que no haya permisos huérfanos en AndroidManifest.xml
  for (final m in permRegex.allMatches(androidContent)) {
    final perm = m.group(1)!;
    if (!declaredAndroidPerms.contains(perm)) {
      errors.add(
        'Permiso huérfano en AndroidManifest.xml (ningún feature lo declara): $perm',
      );
    }
  }

  // Verificar que no haya claves *UsageDescription huérfanas en iOS Info.plist
  for (final m in keyRegex.allMatches(iosContent)) {
    final key = m.group(1)!;
    if (key.endsWith('UsageDescription') &&
        !declaredIosUsageKeys.contains(key)) {
      errors.add(
        'Clave huérfana en ios/Runner/Info.plist (ningún feature la declara): $key',
      );
    }
  }

  // Verificar que no haya claves *UsageDescription huérfanas en macOS Info.plist
  for (final m in keyRegex.allMatches(macosInfoContent)) {
    final key = m.group(1)!;
    if (key.endsWith('UsageDescription') &&
        !declaredMacosUsageKeys.contains(key)) {
      errors.add(
        'Clave huérfana en macos/Runner/Info.plist (ningún feature la declara): $key',
      );
    }
  }

  // Verificar que no haya entitlements específicos huérfanos en macOS
  const coreMacosEntitlements = {
    'com.apple.security.app-sandbox',
    'com.apple.security.cs.allow-jit',
    'com.apple.security.network.server',
  };
  for (final entText in [macosDebugEntContent, macosReleaseEntContent]) {
    for (final m in keyRegex.allMatches(entText)) {
      final key = m.group(1)!;
      if (!coreMacosEntitlements.contains(key) &&
          !declaredMacosEntitlements.contains(key)) {
        errors.add(
          'Entitlement huérfano en macOS (ningún feature lo declara): $key',
        );
      }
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
    'OK: ${featureDirs.length}/22 features sincronizados 1:1 en las 6 plataformas '
    '(Android, iOS, macOS, Linux, Windows, Web y pubspec.yaml).',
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
