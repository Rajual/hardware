import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AndroidManifest.xml', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final declared = RegExp(r'<uses-permission\s+android:name="([^"]+)"')
        .allMatches(manifest)
        .map((m) => m.group(1)!)
        .toSet();

    test('declara los permisos usados por las demos', () {
      const required = {
        'android.permission.INTERNET',
        'android.permission.CAMERA',
        'android.permission.RECORD_AUDIO',
        'android.permission.ACCESS_FINE_LOCATION',
        'android.permission.BLUETOOTH_SCAN',
        'android.permission.BLUETOOTH_CONNECT',
        'android.permission.NFC',
        'android.permission.VIBRATE',
        'android.permission.USE_BIOMETRIC',
      };
      expect(declared.containsAll(required), isTrue,
          reason: 'faltan: ${required.difference(declared)}');
    });

    test('no declara permisos fuera de la lista permitida', () {
      const allowed = {
        'android.permission.INTERNET',
        'android.permission.ACCESS_NETWORK_STATE',
        'android.permission.ACCESS_WIFI_STATE',
        'android.permission.CAMERA',
        'android.permission.RECORD_AUDIO',
        'android.permission.ACCESS_FINE_LOCATION',
        'android.permission.ACCESS_COARSE_LOCATION',
        'android.permission.BLUETOOTH_SCAN',
        'android.permission.BLUETOOTH_CONNECT',
        'android.permission.BLUETOOTH',
        'android.permission.BLUETOOTH_ADMIN',
        'android.permission.NFC',
        'android.permission.VIBRATE',
        'android.permission.USE_BIOMETRIC',
      };
      expect(declared.difference(allowed), isEmpty);
    });
  });

  group('Info.plist', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    const keys = [
      'NSCameraUsageDescription',
      'NSMicrophoneUsageDescription',
      'NSLocationWhenInUseUsageDescription',
      'NSFaceIDUsageDescription',
      'NSBluetoothAlwaysUsageDescription',
      'NFCReaderUsageDescription',
      'NSMotionUsageDescription',
    ];

    for (final key in keys) {
      test('$key tiene una cadena de 1 a 200 caracteres', () {
        final m = RegExp('<key>$key</key>\\s*<string>([^<]*)</string>')
            .firstMatch(plist);
        expect(m, isNotNull, reason: '$key no está declarada');
        final length = m!.group(1)!.trim().runes.length;
        expect(length, inInclusiveRange(1, 200));
      });
    }
  });

  group('macOS Info.plist y Entitlements', () {
    final macPlist = File('macos/Runner/Info.plist').readAsStringSync();
    final debugEnt =
        File('macos/Runner/DebugProfile.entitlements').readAsStringSync();
    final releaseEnt =
        File('macos/Runner/Release.entitlements').readAsStringSync();

    const macKeys = [
      'NSCameraUsageDescription',
      'NSMicrophoneUsageDescription',
      'NSLocationWhenInUseUsageDescription',
      'NSBluetoothAlwaysUsageDescription',
    ];

    for (final key in macKeys) {
      test('macos/Runner/Info.plist incluye $key válida', () {
        final m = RegExp('<key>$key</key>\\s*<string>([^<]*)</string>')
            .firstMatch(macPlist);
        expect(m, isNotNull, reason: '$key no está declarada en macOS');
        final length = m!.group(1)!.trim().runes.length;
        expect(length, inInclusiveRange(1, 200));
      });
    }

    const macEntitlements = [
      'com.apple.security.network.client',
      'com.apple.security.device.camera',
      'com.apple.security.device.audio-input',
      'com.apple.security.personal-information.location',
      'com.apple.security.device.bluetooth',
    ];

    for (final ent in macEntitlements) {
      test('Entitlement $ent declarado en DebugProfile y Release', () {
        expect(debugEnt, contains('<key>$ent</key>'));
        expect(releaseEnt, contains('<key>$ent</key>'));
      });
    }
  });

  group('Inventario didáctico files.yaml por plataforma', () {
    const platforms = ['android', 'ios', 'macos', 'linux', 'windows', 'web'];
    const nonHardware = {'home', 'permissions_debug', '_template'};

    test('Los 22 features tienen files.yaml válido en las 6 plataformas', () {
      final featureDirs = Directory('lib/features')
          .listSync()
          .whereType<Directory>()
          .where((d) {
            final name = d.uri.pathSegments
                .where((s) => s.isNotEmpty)
                .last;
            return !nonHardware.contains(name);
          })
          .toList();

      expect(featureDirs.length, 22);

      for (final dir in featureDirs) {
        for (final plat in platforms) {
          final filesYaml = File('${dir.path}/platform/$plat/files.yaml');
          expect(
            filesYaml.existsSync(),
            isTrue,
            reason: 'Falta ${filesYaml.path}',
          );
          for (final raw in filesYaml.readAsLinesSync()) {
            final trimmed = raw.trim();
            if (!trimmed.startsWith('- ')) continue;
            final rel = trimmed.substring(2).trim();
            expect(
              File(rel).existsSync(),
              isTrue,
              reason: 'Ruta inexistente en ${filesYaml.path}: $rel',
            );
          }
        }
      }
    });
  });
}
