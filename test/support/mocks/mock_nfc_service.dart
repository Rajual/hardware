import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/validators.dart';
import 'package:hardware/features/nfc/domain/nfc_service.dart';

/// Doble de prueba para la demo NFC (no se usa en producción).
class MockNfcService implements NfcService {
  MockNfcService({
    this.disabled = false,
    this.detectDelay = const Duration(seconds: 1),
    this.readOnly = false,
    this.tagPresent = true,
    this.initialRecords = const ['Hola desde una etiqueta simulada'],
  }) : _records = [...initialRecords];

  bool disabled;
  final Duration detectDelay;
  final bool readOnly;

  /// Si es `false`, la espera termina por tiempo agotado.
  final bool tagPresent;
  final List<String> initialRecords;
  final List<String> _records;

  Completer<void>? _cancel;
  int closeCalls = 0;

  @override
  Future<Result<bool>> isAvailable() async => right(true);

  @override
  Future<Result<bool>> isDisabled() async => right(disabled);

  Future<Result<void>> _waitForTag(Duration timeout) async {
    final cancel = _cancel = Completer<void>();
    final wait = tagPresent ? detectDelay : timeout;
    final outcome = await Future.any<String>([
      Future<void>.delayed(wait).then((_) => 'done'),
      Future<void>.delayed(timeout).then((_) => 'timeout'),
      cancel.future.then((_) => 'cancel'),
    ]);
    _cancel = null;
    return switch (outcome) {
      'cancel' => left(const CancelledFailure('Sesión NFC cancelada')),
      'timeout' => left(const TimeoutFailure('No se detectó ninguna etiqueta')),
      _ => right(null),
    };
  }

  @override
  Future<Result<String>> readText({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final r = await readTag(timeout: timeout);
    return r.map((d) => d.records.isEmpty ? '' : d.records.first);
  }

  @override
  Future<Result<NfcTagData>> readTag({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (disabled) return left(const UnsupportedFailure('NFC desactivado'));
    final w = await _waitForTag(timeout);
    return w.map(
      (_) => NfcTagData(technology: 'NfcA, Ndef', records: [..._records]),
    );
  }

  @override
  Future<Result<void>> writeText(
    String text, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (!validateLength(text, 1, 500)) {
      return left(const UnknownFailure('El texto debe tener 1–500 caracteres'));
    }
    if (disabled) return left(const UnsupportedFailure('NFC desactivado'));
    final w = await _waitForTag(timeout);
    return w.flatMap((_) {
      if (readOnly) {
        return left<HardwareFailure, void>(
          const IoFailure('La etiqueta es de solo lectura'),
        );
      }
      _records
        ..clear()
        ..add(text);
      return right<HardwareFailure, void>(null);
    });
  }

  @override
  Future<Result<void>> cancel() async {
    await closeSession();
    return right(null);
  }

  @override
  Future<void> closeSession() async {
    closeCalls++;
    final c = _cancel;
    if (c != null && !c.isCompleted) c.complete();
  }
}
