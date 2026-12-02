import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/battery_service.dart';

sealed class BatteryEvent extends Equatable {
  const BatteryEvent();

  @override
  List<Object?> get props => [];
}

final class BatteryStarted extends BatteryEvent {
  const BatteryStarted();
}

final class BatteryStatusReceived extends BatteryEvent {
  const BatteryStatusReceived(this.status);

  final BatteryStatus status;

  @override
  List<Object?> get props => [status.level, status.state];
}

final class BatteryErrorReceived extends BatteryEvent {
  const BatteryErrorReceived(this.failure);

  final HardwareFailure failure;

  @override
  List<Object?> get props => [failure];
}
