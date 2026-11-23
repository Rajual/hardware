import 'dart:io';

/// Valida y sincroniza las declaraciones de plataforma (`AndroidManifest.xml` e `Info.plist`)
/// a partir de los fragmentos declarados en cada módulo de `lib/features/*/platform/`.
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

  if (!androidManifestFile.existsSync() || !iosInfoPlistFile.existsSync()) {
    stderr.writeln('Error: No se encontraron los archivos de manifiesto de Android o iOS.');
    exit(1);
  }

  final androidContent = androidManifestFile.readAsStringSync();
  final iosContent = iosInfoPlistFile.readAsStringSync();

  final missingAndroidPermissions = <String, List<String>>{};
  final missingIosKeys = <String, List<String>>{};

  for (final entity in featuresDir.listSync()) {
    if (entity is Directory) {
      final featureName = entity.uri.pathSegments.reversed.elementAt(1);
      final androidFragment = File('${entity.path}/platform/android/AndroidManifest.fragment.xml');
      final iosFragment = File('${entity.path}/platform/ios/Info.plist.fragment');

      if (androidFragment.existsSync()) {
        final fragContent = androidFragment.readAsStringSync();
        final regex = RegExp(r'<uses-permission\s+android:name="([^"]+)"');
        for (final match in regex.allMatches(fragContent)) {
          final perm = match.group(1)!;
          if (!androidContent.contains(perm)) {
            missingAndroidPermissions.putIfAbsent(featureName, () => []).add(perm);
          }
        }
      }

      if (iosFragment.existsSync()) {
        final fragContent = iosFragment.readAsStringSync();
        final keyRegex = RegExp(r'<key>([^<]+)</key>');
        for (final match in keyRegex.allMatches(fragContent)) {
          final key = match.group(1)!;
          if (!iosContent.contains('<key>$key</key>')) {
            missingIosKeys.putIfAbsent(featureName, () => []).add(key);
          }
        }
      }
    }
  }

  var hasErrors = false;

  if (missingAndroidPermissions.isNotEmpty) {
    hasErrors = true;
    stdout.writeln('Permisos faltantes en AndroidManifest.xml:');
    missingAndroidPermissions.forEach((feature, perms) {
      stdout.writeln('  [$feature]: ${perms.join(', ')}');
    });
  }

  if (missingIosKeys.isNotEmpty) {
    hasErrors = true;
    stdout.writeln('Claves faltantes en Info.plist:');
    missingIosKeys.forEach((feature, keys) {
      stdout.writeln('  [$feature]: ${keys.join(', ')}');
    });
  }

  if (hasErrors) {
    stderr.writeln('\nError: Existen declaraciones de plataforma no sincronizadas.');
    exit(1);
  } else {
    stdout.writeln('Todas las declaraciones de plataforma en lib/features/*/platform/ están sincronizadas con AndroidManifest.xml e Info.plist.');
    exit(0);
  }
}
