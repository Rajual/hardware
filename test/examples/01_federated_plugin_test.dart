import 'package:battery_plus/battery_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/features/battery/data/real_battery_service.dart';
import 'package:hardware/features/battery/domain/battery_service.dart';

/// Actor de doblaje (Fake) del plugin federado `battery_plus`.
class _FakeBatteryPlugin implements Battery {
  _FakeBatteryPlugin({this.level = 85, this.state = BatteryState.charging, this.error});

  final int level;
  final BatteryState state;
  final Object? error;

  @override
  Future<int> get batteryLevel async {
    if (error != null) throw error!;
    return level;
  }

  @override
  Future<BatteryState> get batteryState async {
    if (error != null) throw error!;
    return state;
  }

  @override
  Stream<BatteryState> get onBatteryStateChanged => Stream.value(state);

  @override
  Future<bool> get isInBatterySaveMode async => false;
}

void main() {
  group('Ejemplo 1: Testing de Plugin Federado (battery_plus)', () {
    test('lee porcentaje y estado de carga usando un plugin simulado', () async {
      final service = RealBatteryService(
        battery: _FakeBatteryPlugin(level: 78, state: BatteryState.discharging),
      );

      final result = await service.current();

      expect(result.isRight(), isTrue);
      result.fold(
        (l) => fail('No se esperaba fallo: $l'),
        (status) {
          expect(status.level, 78);
          expect(status.state, BatteryChargeState.discharging);
        },
      );
    });

    test('convierte UnsupportedError del plugin en UnsupportedFailure tipado', () async {
      final service = RealBatteryService(
        battery: _FakeBatteryPlugin(error: UnsupportedError('Sin batería física')),
      );

      final result = await service.current();

      expect(result.isLeft(), isTrue);
      result.fold(
        (failure) => expect(failure, isA<UnsupportedFailure>()),
        (_) => fail('Se esperaba UnsupportedFailure'),
      );
    });
  });
}
