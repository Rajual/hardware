import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/network_service.dart';

class NetworkState extends Equatable {
  const NetworkState({
    this.info,
    this.failure,
    this.loading = true,
    this.subscriptionActive = false,
  });

  /// Última información conocida; se conserva ante fallos.
  final NetworkInfo? info;
  final HardwareFailure? failure;
  final bool loading;
  final bool subscriptionActive;

  NetworkState copyWith({
    NetworkInfo? info,
    HardwareFailure? failure,
    bool clearFailure = false,
    bool? loading,
    bool? subscriptionActive,
  }) => NetworkState(
    info: info ?? this.info,
    failure: clearFailure ? null : (failure ?? this.failure),
    loading: loading ?? this.loading,
    subscriptionActive: subscriptionActive ?? this.subscriptionActive,
  );

  // Los tipos de conexión, SSID e IP forman parte de la igualdad.
  @override
  List<Object?> get props => [
    (info?.kinds.map((k) => k.index).toList() ?? <int>[])..sort(),
    info?.ssid,
    info?.ipAddress,
    info?.ssidCause,
    failure,
    loading,
    subscriptionActive,
  ];
}
