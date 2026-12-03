import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/platform_channels/data/device_info_api.g.dart';
import 'package:hardware/features/platform_channels/data/device_info_channel.dart';
import 'package:hardware/features/platform_channels/platform/android/jni_device_info_reader.dart';
import 'package:hardware/features/platform_channels/data/native_ticker_channel.dart';
import 'package:hardware/features/platform_channels/domain/device_info.dart';
import 'package:hardware/features/platform_channels/domain/jni_device_info_sample.dart';
import 'package:hardware/features/platform_channels/presentation/bloc/platform_channels_cubit.dart';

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

  test('readDeviceInfoViaDirectJni devuelve UnsupportedFailure fuera de Android', () {
    final r = readDeviceInfoViaDirectJni();
    expect(r.isLeft(), isTrue);
  });

  test('PlatformChannelsCubit compara latencia Pigeon vs Direct JNI', () async {
    final channel = RealDeviceInfoChannel(
      fetch: () async => DeviceInfoDto(
        model: 'Pixel 9',
        osVersion: 'Android 15',
        manufacturer: 'Google',
      ),
    );
    final cubit = PlatformChannelsCubit(
      deviceChannel: channel,
      tickerChannel: RealNativeTickerChannel(
        source: () => const Stream<dynamic>.empty(),
      ),
      jniReader: () => right(
        const JniDeviceInfoSample(
          info: DeviceInfo(
            model: 'Pixel 9',
            osVersion: 'Android 15 (SDK 35)',
            manufacturer: 'Google',
          ),
          elapsedMicros: 38,
          releasedRefs: 5,
        ),
      ),
    );

    await cubit.fetchDeviceInfo();
    expect(cubit.state.deviceInfo?.model, 'Pixel 9');
    expect(cubit.state.pigeonMicros, isNotNull);

    cubit.fetchViaDirectJni();
    expect(cubit.state.jniSample?.elapsedMicros, 38);
    expect(cubit.state.jniSample?.releasedRefs, 5);
    await cubit.close();
  });
}
