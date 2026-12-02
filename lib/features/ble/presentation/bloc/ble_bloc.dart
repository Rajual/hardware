import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/secure_logger.dart';

import '../../domain/ble_service.dart';
import 'ble_event.dart';
import 'ble_state.dart';

export 'ble_event.dart';
export 'ble_state.dart';

/// Duración máxima del escaneo (Req. 8.5).
const Duration kBleScanTimeout = Duration(seconds: 10);

/// Tiempo máximo de conexión (Req. 8.8).
const Duration kBleConnectTimeout = Duration(seconds: 15);

/// Tiempo máximo para liberar recursos al cerrar (Req. 8.16).
const Duration kBleCloseBudget = Duration(milliseconds: 450);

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
