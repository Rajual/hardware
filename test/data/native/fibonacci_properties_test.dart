import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:fpdart/fpdart.dart';
import 'package:glados/glados.dart' hide test, group, setUp, tearDown;
import 'package:hardware/features/ffi/data/fibonacci_dart.dart';
import 'package:hardware/features/ffi/data/fibonacci_native.dart';
import 'package:hardware/features/ffi/data/real_fibonacci_service.dart';
import 'package:hardware/features/ffi/domain/fibonacci_result.dart';
import 'package:hardware/features/ffi/domain/fibonacci_validator.dart';
import 'package:hardware/features/ffi/presentation/bloc/ffi_cubit.dart';

final _cfg = ExploreConfig(numRuns: 100);

void main() {
  test('valores límite fib(0)=0, fib(1)=1, fib(90) conocido', () {
    ft.expect(fibDart(0), 0);
    ft.expect(fibDart(1), 1);
    ft.expect(fibDart(90), 2880067194370816120);
    for (final n in [0, 1, 90]) {
      ft.expect(validateFibInput('$n').isRight(), isTrue);
    }
  });

  Glados(any.intInRange(2, 91), _cfg).test(
    'fib(n) = fib(n-1) + fib(n-2) para n en 2..90',
    (n) {
      ft.expect(fibDart(n), fibDart(n - 1) + fibDart(n - 2));
    },
  );

  Glados(any.intInRange(0, 91), _cfg).test(
    'la función C coincide con Dart si la biblioteca está disponible',
    (n) {
      final native = loadNativeFib();
      if (native == null) {
        // Biblioteca nativa no disponible en el host: se omite la comparación.
        return;
      }
      ft.expect(native(n), fibDart(n));
    },
  );

  Glados(any.intInRange(0, 91), _cfg).test(
    'entradas enteras en [0, 90] son válidas y devuelven el entero',
    (n) {
      ft.expect(validateFibInput('$n').toNullable(), n);
    },
  );

  Glados2(any.intInRange(91, 100000), any.intInRange(0, 5), _cfg).test(
    'enteros fuera de [0, 90], decimales y no numéricos fallan',
    (big, kind) {
      final input = switch (kind) {
        0 => '$big',
        1 => '-$big',
        2 => '$big.5',
        3 => 'x$big',
        _ => '',
      };
      ft.expect(validateFibInput(input).isLeft(), isTrue, reason: input);
    },
  );

  Glados2(any.intInRange(91, 100000), any.intInRange(0, 3), _cfg).test(
    'una entrada inválida no invoca ninguna implementación',
    (big, kind) async {
      var calls = 0;
      final cubit = FfiCubit(
        compute: (n) async {
          calls++;
          throw StateError('no debe invocarse');
        },
      );
      final input = switch (kind) {
        0 => '$big',
        1 => '-$big',
        _ => 'abc$big',
      };
      await cubit.run(input);
      ft.expect(calls, 0);
      ft.expect(cubit.state.error, isNotNull);
      await cubit.close();
    },
  );

  test('computeTimedInIsolate ejecuta en Isolate.run sin enviar DynamicLibrary', () async {
    final service = RealFibonacciService();
    final res = await service.computeTimedInIsolate(10);
    ft.expect(res.isRight(), isTrue);
    ft.expect(res.getOrElse((_) => throw StateError('fail')).value, 55);
  });

  test('FfiCubit usa computeInIsolate cuando useIsolate es true', () async {
    var mainCalls = 0;
    var isolateCalls = 0;
    final cubit = FfiCubit(
      compute: (n) async {
        mainCalls++;
        return right(
          FibonacciResult(value: fibDart(n), dartMicros: 5, onlyDart: true),
        );
      },
      computeInIsolate: (n) async {
        isolateCalls++;
        return right(
          FibonacciResult(
            value: fibDart(n),
            dartMicros: 5,
            nativeMicros: 1,
            onlyDart: false,
          ),
        );
      },
    );

    cubit.setIsolateMode(useIsolate: true);
    await cubit.run('10');
    ft.expect(mainCalls, 0);
    ft.expect(isolateCalls, 1);
    ft.expect(cubit.state.result?.value, 55);
    await cubit.close();
  });
}
