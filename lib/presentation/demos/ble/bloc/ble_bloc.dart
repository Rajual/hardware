import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/logging/secure_logger.dart';
import '../../../../domain/entities/sensitive_value.dart';
import '../../../../domain/failures/hardware_failure.dart';
import '../../../../domain/services/ble_service.dart';

/// Duración máxima del escaneo (Req. 8.5).
const Duration kBleScanTimeout = Duration(seconds: 10);

/// Tiempo máximo de conexión (Req. 8.8).
const Duration kBleConnectTimeout = Duration(seconds: 15);

/// Tiempo máximo para liberar recursos al cerrar (Req. 8.16).
const Duration kBleCloseBudget = Duration(milliseconds: 450);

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

/// Demo BLE (Req. 8.5–8.9, 8.16, 8.17).
class BleBloc extends Bloc<BleEvent, BleState> {
  BleBloc({required BleService service})
    : _service = service,
      super(const BleState()) {
    on<BleStarted>(_onStarted);
    on<BleScanStarted>(_onScanStarted, transformer: droppable());
    on<BleScanStopped>(_onScanStopped);
    on<BleScanUpdated>(_onScanUpdated, transformer: sequential());
    on<BleScanEnded>(_onScanEnded);
    on<BleDeviceSelected>(_onSelected, transformer: droppable());
    on<BleEnableRequested>(_onEnable);
  }

  final BleService _service;
  StreamSubscription<Result<List<BleDevice>>>? _scanSub;

  Future<void> _onStarted(BleStarted event, Emitter<BleState> emit) async {
    final r = await _service.adapterState();
    r.fold(
      (f) => emit(state.copyWith(failure: f)),
      (a) => emit(state.copyWith(adapter: a, clearFailure: true)),
    );
  }

  Future<void> _onScanStarted(
    BleScanStarted event,
    Emitter<BleState> emit,
  ) async {
    final adapter = await _service.adapterState();
    final a = adapter.getOrElse((_) => BleAdapterState.on);
    if (a != BleAdapterState.on) {
      emit(state.copyWith(adapter: a, scanning: false));
      return;
    }
    await _scanSub?.cancel();
    emit(
      state.copyWith(
        adapter: a,
        devices: const [],
        scanning: true,
        clearFailure: true,
      ),
    );
    _scanSub = _service
        .scan(timeout: kBleScanTimeout)
        .listen(
          (r) {
            if (!isClosed) add(BleScanUpdated(r));
          },
          onDone: () {
            if (!isClosed) add(const BleScanEnded());
          },
        );
  }

  Future<void> _onScanStopped(
    BleScanStopped event,
    Emitter<BleState> emit,
  ) async {
    // Detiene primero el hardware (Req. 8.6: < 500 ms) y conserva la lista.
    emit(state.copyWith(scanning: false));
    await _service.stopScan();
    await _scanSub?.cancel();
    _scanSub = null;
  }

  void _onScanUpdated(BleScanUpdated event, Emitter<BleState> emit) {
    event.result.fold(
      (f) => emit(state.copyWith(failure: f, scanning: false)),
      (list) {
        SecureLogger.log(
          'BLE: ${list.length} dispositivos ${list.map((d) => d.id).join(',')}',
          values: [for (final d in list) SensitiveValue(d.id)],
          name: 'ble',
        );
        emit(state.copyWith(devices: list));
      },
    );
  }

  void _onScanEnded(BleScanEnded event, Emitter<BleState> emit) {
    emit(state.copyWith(scanning: false));
  }

  Future<void> _onSelected(
    BleDeviceSelected event,
    Emitter<BleState> emit,
  ) async {
    if (state.scanning) {
      await _service.stopScan();
      await _scanSub?.cancel();
      _scanSub = null;
    }
    emit(
      state.copyWith(
        selectedId: event.deviceId,
        connection: BleConnectionStatus.connecting,
        scanning: false,
        clearFailure: true,
      ),
    );
    final r = await _service.connect(
      event.deviceId,
      timeout: kBleConnectTimeout,
    );
    SecureLogger.log(
      'BLE conexión con ${event.deviceId}: ${r.isRight() ? 'ok' : 'fallo'}',
      values: [SensitiveValue(event.deviceId)],
      name: 'ble',
    );
    r.fold(
      (f) => emit(
        state.copyWith(connection: BleConnectionStatus.failed, failure: f),
      ),
      (_) => emit(state.copyWith(connection: BleConnectionStatus.connected)),
    );
  }

  Future<void> _onEnable(
    BleEnableRequested event,
    Emitter<BleState> emit,
  ) async {
    final r = await _service.requestEnable();
    await r.fold(
      (f) async => emit(
        state.copyWith(enableUnsupported: f is UnsupportedFailure, failure: f),
      ),
      (_) async {
        final a = await _service.adapterState();
        emit(
          state.copyWith(
            adapter: a.getOrElse((_) => BleAdapterState.on),
            enableUnsupported: false,
            clearFailure: true,
          ),
        );
      },
    );
  }

  @override
  Future<void> close() async {
    unawaited(_scanSub?.cancel());
    _scanSub = null;
    try {
      await _service.closeSession().timeout(kBleCloseBudget);
    } on Object {
      // Cierre best-effort dentro del presupuesto de 500 ms.
    }
    return super.close();
  }
}
