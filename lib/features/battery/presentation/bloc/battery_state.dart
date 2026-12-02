import 'package:equatable/equatable.dart';

import '../../domain/battery_service.dart';

class BatteryState extends Equatable {
  const BatteryState({
    this.level,
    this.charge = BatteryChargeState.unknown,
    this.errorMessage,
    this.subscribed = false,
  });

  /// Nivel en [0, 100]; `null` mientras no hay lectura.
  final int? level;
  final BatteryChargeState charge;

  /// Motivo del último fallo (Req. 10.3); se borra en cuanto llega una
  /// lectura válida.
  final String? errorMessage;
  final bool subscribed;

  BatteryState copyWith({
    int? level,
    BatteryChargeState? charge,
    String? errorMessage,
    bool clearError = false,
    bool? subscribed,
  }) => BatteryState(
    level: level ?? this.level,
    charge: charge ?? this.charge,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    subscribed: subscribed ?? this.subscribed,
  );

  @override
  List<Object?> get props => [level, charge, errorMessage, subscribed];
}
