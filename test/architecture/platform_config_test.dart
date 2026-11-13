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
}
