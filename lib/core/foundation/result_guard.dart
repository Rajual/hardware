import 'dart:async';
import 'package:flutter/services.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

/// Traduce cualquier excepción/error en un [HardwareFailure] tipado.
///
/// `MissingPluginException` -> [UnsupportedFailure]. El mensaje usa solo el
/// tipo de la excepción para no filtrar datos sensibles.
HardwareFailure mapExceptionToFailure(Object error) {
  if (error is MissingPluginException) {
    return const UnsupportedFailure('Plugin no disponible en esta plataforma');
  }
  if (error is TimeoutException) {
    return const TimeoutFailure('La operación excedió el tiempo límite');
  }
  if (error is HardwareFailure) {
    return error;
  }
  if (error is PlatformException) {
    return UnknownFailure('Error de plataforma: ${error.code}');
  }
  return UnknownFailure('Error inesperado: ${error.runtimeType}');
}

/// Ejecuta [body] sin propagar excepciones; devuelve `Left` ante cualquier fallo.
Future<Result<T>> guard<T>(Future<T> Function() body) async {
  try {
    return right(await body());
  } on Object catch (e) {
    return left(mapExceptionToFailure(e));
  }
}

/// Envuelve [source] para que cada evento sea `Right` y cada error un `Left`,
/// sin que el stream propague errores al consumidor.
Stream<Result<T>> guardStream<T>(Stream<T> source) {
  return source.transform(
    StreamTransformer<T, Result<T>>.fromHandlers(
      handleData: (data, sink) => sink.add(right(data)),
      handleError: (error, stackTrace, sink) =>
          sink.add(left(mapExceptionToFailure(error))),
    ),
  );
}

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
