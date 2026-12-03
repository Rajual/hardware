import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/features/platform_channels/domain/device_info.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  Glados3(any.letterOrDigits, any.letterOrDigits, any.letterOrDigits, _cfg)
      .test('DeviceInfo.fromMap(info.toMap()) == info',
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
