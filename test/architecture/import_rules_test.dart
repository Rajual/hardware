import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _importRe = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

List<({String file, String uri})> _featureSubdirImports(String sub) {
  final result = <({String file, String uri})>[];
  final featuresDir = Directory('lib/features');
  if (!featuresDir.existsSync()) return result;
  for (final entity in featuresDir.listSync()) {
    if (entity is! Directory) continue;
    final target = Directory('${entity.path}/$sub');
    if (!target.existsSync()) continue;
    for (final file in target.listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final text = file.readAsStringSync();
      for (final m in _importRe.allMatches(text)) {
        result.add((file: file.path, uri: m.group(1)!));
      }
    }
  }
  return result;
}

/// Paquetes de plugins de hardware (dependencias de `pubspec.yaml`).
const _pluginPackages = [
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
];

bool _isPlugin(String uri) =>
    _pluginPackages.any((p) => uri.startsWith('package:$p/'));

bool _touches(String uri, String layer) =>
    uri.startsWith('package:hardware/$layer/') ||
    RegExp('(^|/)$layer/').hasMatch(uri) && !uri.startsWith('package:');

void main() {
  test('dominio no importa flutter, plugins, data ni presentation', () {
    final violations = [
      for (final i in _featureSubdirImports('domain'))
        if (i.uri.startsWith('package:flutter/') ||
            i.uri.startsWith('package:flutter_') ||
            i.uri.startsWith('dart:ui') ||
            i.uri.startsWith('dart:io') ||
            _isPlugin(i.uri) ||
            _touches(i.uri, 'data') ||
            _touches(i.uri, 'presentation'))
          '${i.file}: ${i.uri}',
    ];
    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('presentation no importa data ni plugins', () {
    final violations = [
      for (final i in _featureSubdirImports('presentation'))
        if (_isPlugin(i.uri) || _touches(i.uri, 'data'))
          '${i.file}: ${i.uri}',
    ];
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
