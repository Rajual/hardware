import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/network_service.dart';

sealed class NetworkEvent extends Equatable {
  const NetworkEvent();
  @override
  List<Object?> get props => const [];
}

final class NetworkStarted extends NetworkEvent {
  const NetworkStarted();
}

final class NetworkRetryRequested extends NetworkEvent {
  const NetworkRetryRequested();
}

final class NetworkUpdated extends NetworkEvent {
  const NetworkUpdated(this.result);
  final Result<NetworkInfo> result;
  @override
  List<Object?> get props => [result.isRight()];
}
