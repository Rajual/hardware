import 'package:equatable/equatable.dart';

class DeviceInfo extends Equatable {
  const DeviceInfo({
    required this.model,
    required this.osVersion,
    required this.manufacturer,
  });

  /// Valida que las tres claves existan y sean cadenas no vacías.
  /// Lanza [FormatException] si no; la capa de datos la traduce a
  /// `UnknownFailure`.
  factory DeviceInfo.fromMap(Map<String, Object?> map) {
    String read(String key) {
      final value = map[key];
      if (value is! String || value.isEmpty) {
        throw FormatException('Campo inválido o ausente: $key');
      }
      return value;
    }

    return DeviceInfo(
      model: read('model'),
      osVersion: read('osVersion'),
      manufacturer: read('manufacturer'),
    );
  }

  final String model;
  final String osVersion;
  final String manufacturer;

  Map<String, String> toMap() => {
    'model': model,
    'osVersion': osVersion,
    'manufacturer': manufacturer,
  };

  @override
  List<Object?> get props => [model, osVersion, manufacturer];
}
