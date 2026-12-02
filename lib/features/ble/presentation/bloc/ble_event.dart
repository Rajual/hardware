import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/ble_service.dart';

sealed class BleEvent extends Equatable {
  const BleEvent();
  @override
  List<Object?> get props => const [];
}

final class BleStarted extends BleEvent {
  const BleStarted();
}

final class BleScanStarted extends BleEvent {
  const BleScanStarted();
}

final class BleScanStopped extends BleEvent {
  const BleScanStopped();
}

final class BleScanUpdated extends BleEvent {
  const BleScanUpdated(this.result);
  final Result<List<BleDevice>> result;
  @override
  List<Object?> get props => [result.isRight()];
}

final class BleScanEnded extends BleEvent {
  const BleScanEnded();
}

final class BleDeviceSelected extends BleEvent {
  const BleDeviceSelected(this.deviceId);
  final String deviceId;
  @override
  List<Object?> get props => [deviceId];
}

final class BleEnableRequested extends BleEvent {
  const BleEnableRequested();
}
