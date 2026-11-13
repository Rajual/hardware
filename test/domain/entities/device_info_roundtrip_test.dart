import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/device_info.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  // Feature: native-hardware-showcase-app, Property 19: Ida y vuelta de la información del dispositivo
  // Validates: Requirements 11.1, 16.8
  Glados3(any.letterOrDigits, any.letterOrDigits, any.letterOrDigits, _cfg)
      .test('Property 19: DeviceInfo.fromMap(info.toMap()) == info',
          (model, os, maker) {
    // Se antepone un carácter para garantizar campos no vacíos.
    final info = DeviceInfo(
      model: 'm$model',
      osVersion: 'o$os',
      manufacturer: 'f$maker',
    );
    ft.expect(DeviceInfo.fromMap(info.toMap()), info);
  });
}
