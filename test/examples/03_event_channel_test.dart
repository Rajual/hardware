import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/platform_channels/data/native_ticker_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const eventChannel = EventChannel('hardware/ticker');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(eventChannel, null);
  });

  group('Ejemplo 3: Testing de EventChannel (flujo continuo hardware/ticker)', () {
    test('recibe eventos binarios emitidos desde nativo y cancela limpio', () async {
      var cancelled = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockStreamHandler(
            eventChannel,
            MockStreamHandler.inline(
              onListen: (_, sink) {
                sink.success(1);
                sink.success(2);
                sink.success(3);
              },
              onCancel: (_) => cancelled = true,
            ),
          );

      final channel = RealNativeTickerChannel();
      final values = <int>[];
      final sub = channel.ticks().listen((res) {
        res.fold((_) {}, values.add);
      });

      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(values, [1, 2, 3]);
      expect(cancelled, isTrue);
    });

    test('emite HardwareFailure si el canal nativo reporta un error en el stream', () async {
      final channel = RealNativeTickerChannel(
        source: () => Stream<dynamic>.error(
          MissingPluginException('EventChannel no registrado en el host'),
        ),
      );

      final first = await channel.ticks().first;
      expect(first.isLeft(), isTrue);
      first.fold(
        (failure) => expect(failure, isA<UnsupportedFailure>()),
        (_) => fail('Se esperaba UnsupportedFailure'),
      );
    });
  });
}
