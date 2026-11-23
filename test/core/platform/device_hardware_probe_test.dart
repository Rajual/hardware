import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/platform/availability_resolver.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('hardware/probes');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('NativeDeviceHardwareProbe', () {
    test('parsea sensores presentes y ausentes (caso real SM A346M sin barómetro)', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            expect(call.method, 'probeAll');
            return <String, dynamic>{
              'accelerometer': <String, dynamic>{
                'present': true,
                'info': 'LSM6DSOTR Accelerometer · STM',
                'reason': null,
              },
              'lightSensor': <String, dynamic>{
                'present': true,
                'info': 'TCS3701 Light · AMS, Inc.',
                'reason': null,
              },
              'proximity': <String, dynamic>{
                'present': true,
                'info': 'Ear Hover Proximity Sensor (ProToS) · Samsung',
                'reason': null,
              },
              'barometer': <String, dynamic>{
                'present': false,
                'info': null,
                'reason':
                    'Este dispositivo no cuenta con sensor barométrico (presión).',
              },
            };
          });

      const probe = NativeDeviceHardwareProbe();
      final result = await probe.probeAll();

      expect(
        result[ComponentId.accelerometer],
        const HardwareProbeDetail(
          outcome: ProbeOutcome.ok,
          hardwareInfo: 'LSM6DSOTR Accelerometer · STM',
        ),
      );
      expect(
        result[ComponentId.lightSensor],
        const HardwareProbeDetail(
          outcome: ProbeOutcome.ok,
          hardwareInfo: 'TCS3701 Light · AMS, Inc.',
        ),
      );
      expect(
        result[ComponentId.barometer],
        const HardwareProbeDetail(
          outcome: ProbeOutcome.noHardware,
          reason:
              'Este dispositivo no cuenta con sensor barométrico (presión).',
        ),
      );
    });

    test('devuelve mapa vacío ante MissingPluginException', () async {
      const probe = NativeDeviceHardwareProbe();
      final result = await probe.probeAll();
      expect(result, isEmpty);
    });

    test('devuelve mapa vacío si el canal excede el timeout', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) {
            return Completer<Map<String, dynamic>>().future;
          });

      const probe = NativeDeviceHardwareProbe(
        timeout: Duration(milliseconds: 20),
      );
      final result = await probe.probeAll();
      expect(result, isEmpty);
    });
  });
}
