import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/features/platform_channels/data/device_info_api.g.dart';
import 'package:hardware/features/platform_channels/data/device_info_channel.dart';

void main() {
  test('devuelve DeviceInfo del canal', () async {
    final channel = RealDeviceInfoChannel(
      fetch: () async =>
          DeviceInfoDto(model: 'm', osVersion: 'o', manufacturer: 'f'),
    );
    final r = await channel.getDeviceInfo();
    expect(r.isRight(), isTrue);
    expect(r.getOrElse((_) => throw StateError('x')).model, 'm');
  });

  test('MissingPluginException devuelve UnsupportedFailure', () async {
    final channel = RealDeviceInfoChannel(
      fetch: () async => throw MissingPluginException(),
    );
    final r = await channel.getDeviceInfo();
    r.match(
      (f) => expect(f, isA<UnsupportedFailure>()),
      (_) => fail('esperaba fallo'),
    );
  });

  test('excede el tiempo y devuelve TimeoutFailure', () async {
    final channel = RealDeviceInfoChannel(
      timeout: const Duration(milliseconds: 20),
      fetch: () => Completer<DeviceInfoDto>().future,
    );
    final r = await channel.getDeviceInfo();
    r.match(
      (f) => expect(f, isA<TimeoutFailure>()),
      (_) => fail('esperaba fallo'),
    );
  });

  test('campos vacíos devuelven UnknownFailure', () async {
    final channel = RealDeviceInfoChannel(
      fetch: () async =>
          DeviceInfoDto(model: '', osVersion: 'o', manufacturer: 'f'),
    );
    final r = await channel.getDeviceInfo();
    r.match(
      (f) => expect(f, isA<UnknownFailure>()),
      (_) => fail('esperaba fallo'),
    );
  });
}
