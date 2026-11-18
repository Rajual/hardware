import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/presentation/learning/bloc/series_cubit.dart';

final _t0 = DateTime.utc(2025, 1, 1);
DateTime _at(int ms) => _t0.add(Duration(milliseconds: ms));

void main() {
  group('SeriesCubit', () {
    test('estado inicial: ventana vacía', () {
      final cubit = SeriesCubit(seriesCount: 3);
      expect(cubit.state.window.isEmpty, isTrue);
      expect(cubit.state.seriesCount, 3);
      cubit.close();
    });

    blocTest<SeriesCubit, SeriesState>(
      'emite como máximo 15 estados en 1 s pero ingiere todas las muestras',
      build: () => SeriesCubit(seriesCount: 1),
      act: (cubit) {
        // 100 muestras a 100 Hz (10 ms) durante ~1 s.
        for (var i = 0; i < 100; i++) {
          cubit.add([i.toDouble()], _at(i * 10));
        }
      },
      verify: (cubit) {
        expect(cubit.state.window.length, lessThanOrEqualTo(100));
      },
      expect: () => hasLength(lessThanOrEqualTo(15)),
    );

    test('la ventana interna conserva todas las muestras aunque no emita', () {
      final cubit = SeriesCubit(seriesCount: 1);
      final states = <SeriesState>[];
      final sub = cubit.stream.listen(states.add);
      for (var i = 0; i < 50; i++) {
        cubit.add([i.toDouble()], _at(i * 5));
      }
      // Fuerza una emisión posterior: la ventana emitida incluye todo.
      cubit.add([99], _at(2000));
      return Future<void>.delayed(Duration.zero).then((_) async {
        expect(states.length, lessThan(51));
        expect(states.last.window.length, 51);
        await sub.cancel();
        await cubit.close();
      });
    });

    blocTest<SeriesCubit, SeriesState>(
      'ignora muestras con longitud distinta o no finitas',
      build: () => SeriesCubit(seriesCount: 2),
      act: (cubit) {
        cubit.add([1], _at(0));
        cubit.add([1, double.nan], _at(1000));
        cubit.add([1, double.infinity], _at(2000));
      },
      expect: () => <SeriesState>[],
    );

    blocTest<SeriesCubit, SeriesState>(
      'descarta muestras fuera de orden sin emitir',
      build: () => SeriesCubit(seriesCount: 1),
      act: (cubit) {
        cubit.add([1], _at(5000));
        cubit.add([2], _at(1000)); // anterior: descartada
      },
      verify: (cubit) => expect(cubit.state.window.length, 1),
      expect: () => hasLength(1),
    );

    blocTest<SeriesCubit, SeriesState>(
      'clear vacía la ventana y reinicia el limitador',
      build: () => SeriesCubit(seriesCount: 1),
      act: (cubit) {
        cubit.add([1], _at(0));
        cubit.clear();
        // Misma marca: sin reinicio del limitador no se emitiría.
        cubit.add([2], _at(10));
      },
      verify: (cubit) {
        expect(cubit.state.window.length, 1);
        expect(cubit.state.window.items.single.value, [2.0]);
      },
      expect: () => [
        isA<SeriesState>().having((s) => s.window.length, 'len', 1),
        isA<SeriesState>().having((s) => s.window.isEmpty, 'vacía', isTrue),
        isA<SeriesState>().having((s) => s.window.length, 'len', 1),
      ],
    );

    test('tras close, add y clear no emiten ni lanzan', () async {
      final cubit = SeriesCubit(seriesCount: 1);
      await cubit.close();
      expect(() => cubit.add([1], _at(0)), returnsNormally);
      expect(cubit.clear, returnsNormally);
      expect(cubit.isClosed, isTrue);
    });
  });
}
