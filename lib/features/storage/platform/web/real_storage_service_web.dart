import 'dart:js_interop';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';

import '../../domain/storage_service.dart';

@JS('localStorage.length')
external int get _storageLength;

@JS('localStorage.key')
external String? _storageKey(int index);

@JS('localStorage.getItem')
external String? _getItem(String key);

@JS('localStorage.setItem')
external void _setItem(String key, String value);

@JS('localStorage.removeItem')
external void _removeItem(String key);

const String kNoSavedContentMessage = 'No hay contenido guardado';

HardwareFailure mapStorageError(Object error) => mapExceptionToFailure(error);

/// Implementación Web de [StorageService] usando `localStorage`.
class RealStorageService implements StorageService {
  RealStorageService.documents() : _prefix = 'hw_docs_';

  RealStorageService.temporary() : _prefix = 'hw_temp_';

  final String _prefix;

  String _key(String name) => '$_prefix$name';

  @override
  Future<Result<void>> write(String name, String content) async {
    try {
      _setItem(_key(name), content);
      return right(null);
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }

  @override
  Future<Result<String>> read(String name) async {
    try {
      final value = _getItem(_key(name));
      if (value == null) {
        return left(const IoFailure(kNoSavedContentMessage));
      }
      return right(value);
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }

  @override
  Future<Result<List<String>>> list() async {
    try {
      final names = <String>[];
      final count = _storageLength;
      for (var i = 0; i < count; i++) {
        final k = _storageKey(i);
        if (k != null && k.startsWith(_prefix)) {
          names.add(k.substring(_prefix.length));
        }
      }
      return right(names);
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }

  @override
  Future<Result<void>> delete(String name) async {
    try {
      _removeItem(_key(name));
      return right(null);
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }
}
