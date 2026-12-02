import 'package:equatable/equatable.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';

import '../../domain/ble_service.dart';

class BleState extends Equatable {
  const BleState({
    this.adapter,
    this.devices = const [],
    this.scanning = false,
    this.selectedId,
    this.connection,
    this.failure,
    this.enableUnsupported = false,
  });

  final BleAdapterState? adapter;

  /// Se conserva al detener el escaneo (Req. 8.6).
  final List<BleDevice> devices;
  final bool scanning;
  final String? selectedId;
  final BleConnectionStatus? connection;
  final HardwareFailure? failure;

  /// `true` si la plataforma no permite activar el Bluetooth desde la app y
  /// debe ofrecerse abrir los ajustes (Req. 8.9).
  final bool enableUnsupported;

  BleState copyWith({
    BleAdapterState? adapter,
    List<BleDevice>? devices,
    bool? scanning,
    String? selectedId,
    BleConnectionStatus? connection,
    HardwareFailure? failure,
    bool clearFailure = false,
    bool? enableUnsupported,
  }) => BleState(
    adapter: adapter ?? this.adapter,
    devices: devices ?? this.devices,
    scanning: scanning ?? this.scanning,
    selectedId: selectedId ?? this.selectedId,
    connection: connection ?? this.connection,
    failure: clearFailure ? null : (failure ?? this.failure),
    enableUnsupported: enableUnsupported ?? this.enableUnsupported,
  );

  @override
  List<Object?> get props => [
    adapter,
    devices.map((d) => [d.id, d.name, d.rssi]).toList(),
    scanning,
    selectedId,
    connection,
    failure,
    enableUnsupported,
  ];
}
