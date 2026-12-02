import 'dart:async';

import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';

import '../domain/native_ticker_channel.dart';

/// Nombre del EventChannel nativo (Req. 11.3).
const String kTickerChannelName = 'hardware/ticker';

/// [NativeTickerChannel] real sobre `EventChannel('hardware/ticker')`.
///
/// Ante `MissingPluginException` emite un [UnsupportedFailure] tipado; nunca
/// degrada a un contador simulado. Cancelar la suscripción dispara
/// `onCancel` nativo (Req. 11.4).
class RealNativeTickerChannel implements NativeTickerChannel {
  RealNativeTickerChannel({Stream<dynamic> Function()? source})
    : _source =
          source ??
          (() =>
              const EventChannel(kTickerChannelName).receiveBroadcastStream());

  final Stream<dynamic> Function() _source;

  @override
  Stream<Result<int>> ticks() {
    late StreamController<Result<int>> controller;
    StreamSubscription<dynamic>? sub;

    controller = StreamController<Result<int>>(
      onListen: () {
        sub = _source().listen(
          (event) {
            if (event is int) {
              controller.add(right(event));
            } else {
              controller.add(
                left(const UnknownFailure('Evento de ticker inválido')),
              );
            }
          },
          onError: (Object error) {
            if (error is MissingPluginException) {
              controller.add(
                left(
                  const UnsupportedFailure(
                    'El ticker nativo no está disponible en este dispositivo',
                  ),
                ),
              );
            } else {
              controller.add(left(mapExceptionToFailure(error)));
            }
          },
          onDone: controller.close,
        );
      },
      onCancel: () async {
        await sub?.cancel();
      },
    );

    return controller.stream;
  }
}
