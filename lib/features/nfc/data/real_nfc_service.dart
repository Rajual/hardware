import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';
import 'package:hardware/core/sensor/sensor_display.dart';
import 'package:nfc_manager/ndef_record.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:nfc_manager/nfc_manager_android.dart';
import 'package:nfc_manager/nfc_manager_ios.dart';

import '../domain/nfc_service.dart';

/// NFC real con `nfc_manager` 4.x (Req. 8.11–8.14, 8.16, 15.3).
///
/// Mantiene como máximo una sesión; cada operación termina siempre con
/// `stopSession` (éxito, error, tiempo agotado o cancelación).
class RealNfcService implements NfcService {
  Completer<Result<Object?>>? _pending;

  @override
  Future<Result<bool>> isAvailable() => _guardNfc(() async {
    final a = await NfcManager.instance.checkAvailability();
    return a != NfcAvailability.unsupported;
  });

  @override
  Future<Result<bool>> isDisabled() => _guardNfc(() async {
    final a = await NfcManager.instance.checkAvailability();
    return a == NfcAvailability.disabled;
  });

  @override
  Future<Result<String>> readText({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final r = await readTag(timeout: timeout);
    return r.flatMap(
      (d) => d.records.isEmpty
          ? left<HardwareFailure, String>(
              const IoFailure('La etiqueta no contiene registros NDEF'),
            )
          : right<HardwareFailure, String>(d.records.first),
    );
  }

  @override
  Future<Result<NfcTagData>> readTag({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final r = await _runSession<NfcTagData>(timeout, (tag) async {
      final message = await _readMessage(tag);
      return NfcTagData(
        technology: _technology(tag),
        records: message?.records.map(_describeRecord).toList() ?? const [],
      );
    });
    return r;
  }

  @override
  Future<Result<void>> writeText(
    String text, {
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (!validateLength(text, 1, 500)) {
      return left(const UnknownFailure('El texto debe tener 1–500 caracteres'));
    }
    final r = await _runSession<void>(timeout, (tag) async {
      await _writeMessage(tag, NdefMessage(records: [textRecord(text)]));
    });
    return r;
  }

  @override
  Future<Result<void>> cancel() async {
    await closeSession();
    return right(null);
  }

  @override
  Future<void> closeSession() async {
    final p = _pending;
    _pending = null;
    if (p != null && !p.isCompleted) {
      p.complete(left(const CancelledFailure('Sesión NFC cancelada')));
    }
    try {
      await NfcManager.instance.stopSession().timeout(
        const Duration(milliseconds: 450),
      );
    } on Object {
      // Cierre best-effort: nunca propaga.
    }
  }

  Future<Result<T>> _runSession<T>(
    Duration timeout,
    Future<T> Function(NfcTag tag) onTag,
  ) async {
    await closeSession();
    final completer = Completer<Result<Object?>>();
    _pending = completer;
    Result<T> typed(Result<Object?> r) => r.map((v) => v as T);

    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        completer.complete(
          left(const TimeoutFailure('No se detectó ninguna etiqueta en 30 s')),
        );
      }
    });
    try {
      await NfcManager.instance.startSession(
        pollingOptions: {NfcPollingOption.iso14443, NfcPollingOption.iso15693},
        alertMessageIos: 'Acerca la etiqueta NFC',
        onDiscovered: (tag) async {
          if (completer.isCompleted) return;
          try {
            completer.complete(right(await onTag(tag)));
          } on Object catch (e) {
            completer.complete(left(_mapNfcError(e)));
          }
        },
        onSessionErrorIos: (_) {
          if (!completer.isCompleted) {
            completer.complete(
              left(const CancelledFailure('Sesión NFC cancelada')),
            );
          }
        },
      );
      return typed(await completer.future);
    } on Object catch (e) {
      return left(_mapNfcError(e));
    } finally {
      timer.cancel();
      if (identical(_pending, completer)) _pending = null;
      try {
        await NfcManager.instance.stopSession().timeout(
          const Duration(milliseconds: 450),
        );
      } on Object {
        // Ya cerrada.
      }
    }
  }

  Future<NdefMessage?> _readMessage(NfcTag tag) async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final ndef = NdefAndroid.from(tag);
        if (ndef == null) throw const _NoNdef();
        return ndef.cachedNdefMessage ?? await ndef.getNdefMessage();
      case TargetPlatform.iOS:
        final ndef = NdefIos.from(tag);
        if (ndef == null) throw const _NoNdef();
        return ndef.cachedNdefMessage ?? await ndef.readNdef();
      default:
        throw UnsupportedError('NFC');
    }
  }

  Future<void> _writeMessage(NfcTag tag, NdefMessage message) async {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final ndef = NdefAndroid.from(tag);
        if (ndef == null) throw const _NoNdef();
        if (!ndef.isWritable) throw const _ReadOnly();
        await ndef.writeNdefMessage(message);
      case TargetPlatform.iOS:
        final ndef = NdefIos.from(tag);
        if (ndef == null) throw const _NoNdef();
        final status = (await ndef.queryNdefStatus()).status;
        if (status != NdefStatusIos.readWrite) throw const _ReadOnly();
        await ndef.writeNdef(message);
      default:
        throw UnsupportedError('NFC');
    }
  }

  String _technology(NfcTag tag) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final t = NfcTagAndroid.from(tag);
      if (t != null && t.techList.isNotEmpty) {
        return t.techList.map((e) => e.split('.').last).join(', ');
      }
    }
    return 'NDEF';
  }

  HardwareFailure _mapNfcError(Object e) {
    if (e is _NoNdef) {
      return const IoFailure('La etiqueta no admite NDEF');
    }
    if (e is _ReadOnly) {
      return const IoFailure('La etiqueta es de solo lectura');
    }
    if (e is UnsupportedError) {
      return const UnsupportedFailure('NFC no soportado en esta plataforma');
    }
    return mapExceptionToFailure(e);
  }

  Future<Result<T>> _guardNfc<T>(Future<T> Function() body) async {
    try {
      return right(await body());
    } on UnsupportedError {
      return left(
        const UnsupportedFailure('NFC no soportado en esta plataforma'),
      );
    } on Object catch (e) {
      return left(mapExceptionToFailure(e));
    }
  }
}

class _NoNdef implements Exception {
  const _NoNdef();
}

class _ReadOnly implements Exception {
  const _ReadOnly();
}

/// Registro NDEF de texto bien conocido (tipo `T`, idioma `en`, UTF-8).
NdefRecord textRecord(String text, {String languageCode = 'en'}) {
  final lang = ascii.encode(languageCode);
  final body = utf8.encode(text);
  final payload = Uint8List.fromList([lang.length, ...lang, ...body]);
  return NdefRecord(
    typeNameFormat: TypeNameFormat.wellKnown,
    type: Uint8List.fromList(const [0x54]),
    identifier: Uint8List(0),
    payload: payload,
  );
}

/// Texto de un registro NDEF de texto, o una descripción genérica.
String _describeRecord(NdefRecord r) {
  final isText =
      r.typeNameFormat == TypeNameFormat.wellKnown &&
      r.type.length == 1 &&
      r.type.first == 0x54 &&
      r.payload.isNotEmpty;
  if (!isText) {
    return 'Registro ${r.typeNameFormat.name} (${r.payload.length} bytes)';
  }
  final langLen = r.payload.first & 0x3F;
  final start = (1 + langLen).clamp(0, r.payload.length);
  return utf8.decode(r.payload.sublist(start), allowMalformed: true);
}

/// Expuesto para pruebas.
@visibleForTesting
String describeNdefRecord(NdefRecord r) => _describeRecord(r);
