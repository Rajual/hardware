import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart' hide expect, test, group;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/platform/guard.dart';
import 'package:hardware/domain/failures/hardware_failure.dart';

final _cfg = ExploreConfig(numRuns: 100);

/// Fábrica de errores variados: [kind] selecciona el tipo, [text] el contenido.
Object _errorFor(int kind, String text) {
  switch (kind) {
    case 0:
      return MissingPluginException(text);
    case 1:
      return PlatformException(code: text, message: text);
    case 2:
      return TimeoutException(text);
    case 3:
      return StateError(text);
    case 4:
      return FormatException(text);
    case 5:
      return UnknownFailure(text);
    default:
      return Exception(text);
  }
}

void _expectMapped(Object error, HardwareFailure failure) {
  if (error is MissingPluginException) {
    ft.expect(failure, isA<UnsupportedFailure>());
  }
  if (error is TimeoutException) {
    ft.expect(failure, isA<TimeoutFailure>());
  }
}

void main() {
  // Feature: native-hardware-showcase-app, Property 6: Los servicios no propagan excepciones
  // Validates: Requirements 2.8, 13.9, 15.7, 15.8
  Glados2(any.intInRange(0, 7), any.letterOrDigits, _cfg).test(
    'Property 6: guard devuelve Left tipado y nunca lanza',
    (kind, text) async {
      final error = _errorFor(kind, text);

      // Fallo síncrono dentro del cuerpo.
      final syncThrow = await guard<int>(() => throw error);
      // Fallo asíncrono.
      final asyncThrow = await guard<int>(() async => throw error);

      for (final r in [syncThrow, asyncThrow]) {
        ft.expect(r.isLeft(), isTrue);
        final failure = r.getLeft().toNullable()!;
        ft.expect(failure, isA<HardwareFailure>());
        _expectMapped(error, failure);
      }
    },
  );

  // Feature: native-hardware-showcase-app, Property 6: Los servicios no propagan excepciones
  // Validates: Requirements 2.8, 13.9, 15.7, 15.8
  Glados(any.int, _cfg).test(
    'Property 6: guard devuelve Right con el valor cuando no hay excepción',
    (value) async {
      final r = await guard<int>(() async => value);
      ft.expect(r.getRight().toNullable(), value);
    },
  );

  // Feature: native-hardware-showcase-app, Property 6: Los servicios no propagan excepciones
  // Validates: Requirements 2.8, 13.9, 15.7, 15.8
  Glados2(any.intInRange(0, 7), any.letterOrDigits, _cfg).test(
    'Property 6: guardStream convierte errores en Left sin errores no capturados',
    (kind, text) async {
      final error = _errorFor(kind, text);
      final source = Stream<int>.multi((c) {
        c.add(1);
        c.addError(error);
        c.add(2);
        c.close();
      });

      final errors = <Object>[];
      final results = await guardStream(source)
          .handleError((Object e) => errors.add(e))
          .toList();

      ft.expect(errors, isEmpty);
      ft.expect(results, hasLength(3));
      ft.expect(results[0].getRight().toNullable(), 1);
      ft.expect(results[1].isLeft(), isTrue);
      final failure = results[1].getLeft().toNullable()!;
      ft.expect(failure, isA<HardwareFailure>());
      _expectMapped(error, failure);
      ft.expect(results[2].getRight().toNullable(), 2);
    },
  );
}
