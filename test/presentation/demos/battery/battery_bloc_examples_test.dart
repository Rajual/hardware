import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/battery/domain/battery_service.dart';
import 'package:hardware/features/battery/presentation/bloc/battery_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockBattery extends Mock implements BatteryService {}

Result<BatteryStatus> _status(int level, BatteryChargeState s) =>
    Right(BatteryStatus(level: level, state: s));

void main() {
  late _MockBattery real;

  setUp(() {
    real = _MockBattery();
  });

  blocTest<BatteryBloc, BatteryState>(
    'éxito: suscribe y publica nivel y estado de carga',
    build: () {
      when(() => real.watch()).thenAnswer(
        (_) => Stream.value(_status(80, BatteryChargeState.charging)),
      );
      return BatteryBloc(service: real);
    },
    act: (b) => b.add(const BatteryStarted()),
    expect: () => [
      const BatteryState(subscribed: true),
      const BatteryState(
        subscribed: true,
        level: 80,
        charge: BatteryChargeState.charging,
      ),
    ],
  );

  blocTest<BatteryBloc, BatteryState>(
    'fallo tipado: conserva el motivo, nunca cambia a una implementación '
    'simulada (Req. 10.3)',
    build: () {
      when(() => real.watch()).thenAnswer(
        (_) => Stream.value(
          const Left(UnsupportedFailure('Batería no disponible')),
        ),
      );
      return BatteryBloc(service: real);
    },
    act: (b) => b.add(const BatteryStarted()),
    expect: () => [
      const BatteryState(subscribed: true),
      const BatteryState(
        subscribed: false,
        errorMessage: 'Batería no disponible',
      ),
    ],
  );

  blocTest<BatteryBloc, BatteryState>(
    'reintento (BatteryStarted) vuelve a suscribirse al mismo servicio real '
    'tras un fallo y se recupera',
    build: () {
      var first = true;
      when(() => real.watch()).thenAnswer((_) {
        if (first) {
          first = false;
          return Stream.value(
            const Left(UnsupportedFailure('Batería no disponible')),
          );
        }
        return Stream.value(_status(80, BatteryChargeState.charging));
      });
      return BatteryBloc(service: real);
    },
    act: (b) async {
      b.add(const BatteryStarted());
      await Future<void>.delayed(Duration.zero);
      b.add(const BatteryStarted());
    },
    expect: () => [
      const BatteryState(subscribed: true),
      const BatteryState(
        subscribed: false,
        errorMessage: 'Batería no disponible',
      ),
      const BatteryState(
        subscribed: true,
        errorMessage: 'Batería no disponible',
      ),
      const BatteryState(
        subscribed: true,
        level: 80,
        charge: BatteryChargeState.charging,
      ),
    ],
  );

  test('cerrar cancela la suscripción al servicio', () async {
    var cancelled = false;
    when(() => real.watch()).thenAnswer(
      (_) => const Stream<Result<BatteryStatus>>.empty().asBroadcastStream(
        onCancel: (_) => cancelled = true,
      ),
    );
    final bloc = BatteryBloc(service: real)..add(const BatteryStarted());
    await pumpEventQueue();
    await bloc.close();
    expect(cancelled, isTrue);
  });
}
