import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/foundation/hardware_failure.dart';
import 'package:hardware/core/foundation/result_guard.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/storage_service.dart';

/// Mensaje cuando el archivo no existe (Req. 10.8).
const String kNoSavedContentMessage = 'No hay contenido guardado';

/// Traduce un error de E/S a un fallo con la causa (Req. 10.6).
HardwareFailure mapStorageError(Object error) {
  if (error is FileSystemException) {
    final code = error.osError?.errorCode;
    // 28 = ENOSPC (Linux/macOS), 112 = ERROR_DISK_FULL (Windows).
    if (code == 28 || code == 112) {
      return const IoFailure('No hay espacio suficiente en el dispositivo');
    }
    // 1 = EPERM, 13 = EACCES, 5 = ERROR_ACCESS_DENIED (Windows).
    if (code == 1 || code == 13 || code == 5) {
      return const IoFailure('Permisos insuficientes del sistema de archivos');
    }
    return const IoFailure('Error de entrada/salida al acceder al archivo');
  }
  return mapExceptionToFailure(error);
}

/// Implementación real con `path_provider` (Req. 10.4, 10.6, 10.7, 10.8).
///
/// Escribe en un archivo auxiliar y lo renombra, de modo que un fallo
/// conserva el contenido previo. [directoryProvider] resuelve el directorio
/// (documentos o temporal) y es sustituible en pruebas.
class RealStorageService implements StorageService {
  RealStorageService.documents()
    : _directoryProvider = getApplicationDocumentsDirectory;

  RealStorageService.temporary() : _directoryProvider = getTemporaryDirectory;

  RealStorageService.withDirectory(Future<Directory> Function() provider)
    : _directoryProvider = provider;

  final Future<Directory> Function() _directoryProvider;

  static final RegExp _validName = RegExp(r'^[A-Za-z0-9_.-]{1,100}$');

  bool _isSafeName(String name) =>
      _validName.hasMatch(name) && name != '.' && name != '..';

  Future<File> _file(String name) async {
    final dir = await _directoryProvider();
    return File('${dir.path}${Platform.pathSeparator}$name');
  }

  @override
  Future<Result<void>> write(String name, String content) async {
    if (!_isSafeName(name)) {
      return left(const IoFailure('Nombre de archivo no válido'));
    }
    try {
      final target = await _file(name);
      final tmp = File('${target.path}.tmp');
      try {
        await tmp.writeAsString(content, flush: true);
        await tmp.rename(target.path);
      } on Object {
        try {
          if (tmp.existsSync()) await tmp.delete();
        } on Object {
          // Limpieza best-effort.
        }
        rethrow;
      }
      return right(null);
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }

  @override
  Future<Result<String>> read(String name) async {
    if (!_isSafeName(name)) {
      return left(const IoFailure('Nombre de archivo no válido'));
    }
    try {
      final file = await _file(name);
      if (!file.existsSync()) {
        return left(const IoFailure(kNoSavedContentMessage));
      }
      return right(await file.readAsString());
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }

  @override
  Future<Result<List<String>>> list() async {
    try {
      final dir = await _directoryProvider();
      final names = <String>[];
      await for (final e in dir.list(followLinks: false)) {
        if (e is File) {
          final name = e.uri.pathSegments.last;
          if (name.endsWith('.demo.txt')) names.add(name);
        }
      }
      return right(names);
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }

  @override
  Future<Result<void>> delete(String name) async {
    if (!_isSafeName(name)) {
      return left(const IoFailure('Nombre de archivo no válido'));
    }
    try {
      final file = await _file(name);
      if (file.existsSync()) await file.delete();
      return right(null);
    } on Object catch (e) {
      return left(mapStorageError(e));
    }
  }
}
