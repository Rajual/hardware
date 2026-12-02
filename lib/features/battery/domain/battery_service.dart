import 'package:hardware/core/foundation/hardware_failure.dart';

enum BatteryChargeState { charging, discharging, full, unknown }

class BatteryStatus {
  const BatteryStatus({required this.level, required this.state});

  /// Nivel en [0, 100].
  final int level;
  final BatteryChargeState state;
}

abstract interface class BatteryService {
  Future<Result<BatteryStatus>> current();
  Stream<Result<BatteryStatus>> watch();
}
