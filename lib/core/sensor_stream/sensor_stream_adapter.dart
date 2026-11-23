import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';

import 'package:hardware/core/feature/hardware_failure.dart';

/// Adapta un stream crudo de plugin a `Stream<Result<T>>` (Req. 7.1, 7.8, 7.12).
///
/// Nunca cambia a una implementación simulada: cualquier error se traduce a
/// un [HardwareFailure] tipado y se propaga como `Left`. Sin el plugin nativo
/// (`MissingPluginException`), el fallo es [UnsupportedFailure] con un
/// mensaje en español que nombra al sensor.
Stream<Result<T>> adaptSensorStream<E, T>({
  required Stream<E> Function() source,
  required T Function(E event) map,
  required String sensorName,
}) async* {
  try {
    await for (final event in source()) {
      yield right(map(event));
    }
  } on MissingPluginException {
    yield left(
      UnsupportedFailure('$sensorName no está disponible en este dispositivo'),
    );
  } on PlatformException catch (e) {
    yield left(UnsupportedFailure(e.message ?? '$sensorName no disponible'));
  } on Object {
    yield left(UnknownFailure('Error leyendo $sensorName'));
  }
}
