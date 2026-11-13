import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:fpdart/fpdart.dart';

import '../../core/platform/guard.dart';
import '../../domain/failures/hardware_failure.dart';
import '../../domain/rules/validators.dart';
import '../../domain/services/battery_service.dart';

/// Intervalo de sondeo del nivel de batería; garantiza actualizar en menos
/// de 2 s (Req. 10.2), porque battery_plus no notifica cambios de nivel.
const Duration kBatteryPollInterval = Duration(seconds: 1);

/// Traduce el estado de battery_plus al del dominio.
BatteryChargeState mapBatteryState(BatteryState state) => switch (state) {
  BatteryState.charging => BatteryChargeState.charging,
  BatteryState.discharging => BatteryChargeState.discharging,
  BatteryState.full => BatteryChargeState.full,
  _ => BatteryChargeState.unknown,
};

HardwareFailure _toFailure(Object error) {
  if (error is UnsupportedError) {
    return const UnsupportedFailure(
      'La plataforma no expone información de batería',
    );
  }
  return mapExceptionToFailure(error);
}

/// Implementación real con `battery_plus` (Req. 10.1, 10.2, 10.3).
///
/// No propaga excepciones: devuelve `Left` con un [HardwareFailure].
class RealBatteryService implements BatteryService {
  RealBatteryService({
    Battery? battery,
    this.pollInterval = kBatteryPollInterval,
  }) : _battery = battery ?? Battery();

  final Battery _battery;
  final Duration pollInterval;

  Future<BatteryStatus> _read() async {
    final level = await _battery.batteryLevel;
    final state = await _battery.batteryState;
    return BatteryStatus(
      level: normalizeBattery(level),
      state: mapBatteryState(state),
    );
  }

  @override
  Future<Result<BatteryStatus>> current() async {
    try {
      return right(await _read());
    } on Object catch (e) {
      return left(_toFailure(e));
    }
  }

  @override
  Stream<Result<BatteryStatus>> watch() {
    late final StreamController<Result<BatteryStatus>> controller;
    Timer? timer;
    StreamSubscription<BatteryState>? stateSub;
    BatteryStatus? last;
    var reading = false;

    Future<void> emitCurrent() async {
      if (reading || controller.isClosed) return;
      reading = true;
      final result = await current();
      reading = false;
      if (controller.isClosed) return;
      result.fold((f) => controller.add(left(f)), (status) {
        final prev = last;
        if (prev == null ||
            prev.level != status.level ||
            prev.state != status.state) {
          last = status;
          controller.add(right(status));
        }
      });
    }

    controller = StreamController<Result<BatteryStatus>>(
      onListen: () {
        unawaited(emitCurrent());
        timer = Timer.periodic(pollInterval, (_) => unawaited(emitCurrent()));
        try {
          stateSub = _battery.onBatteryStateChanged.listen(
            (_) => unawaited(emitCurrent()),
            onError: (Object e) => controller.add(left(_toFailure(e))),
          );
        } on Object catch (e) {
          controller.add(left(_toFailure(e)));
        }
      },
      onCancel: () async {
        timer?.cancel();
        timer = null;
        final sub = stateSub;
        stateSub = null;
        await sub?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }
}
