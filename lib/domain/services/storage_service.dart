import '../failures/hardware_failure.dart';

abstract interface class StorageService {
  Future<Result<void>> write(String name, String content);
  Future<Result<String>> read(String name);
  Future<Result<List<String>>> list();

  /// Borra un archivo; cada resultado es independiente.
  Future<Result<void>> delete(String name);
}
