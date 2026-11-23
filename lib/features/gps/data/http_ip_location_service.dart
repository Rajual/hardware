import 'dart:async';
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:hardware/core/feature/hardware_failure.dart';
import 'package:hardware/core/sensor_stream/validators.dart';
import 'package:http/http.dart' as http;

import '../domain/geo_position.dart';
import '../domain/ip_location_service.dart';

/// Tiempo máximo de la petición por IP (Req. 5.10).
const Duration kIpLocationTimeout = Duration(seconds: 10);

/// Geolocalización aproximada por IP.
///
/// Solo con consentimiento; una única petición HTTPS GET sin cuerpo, sin
/// cabeceras ni parámetros con datos del usuario (Req. 5.10, 5.11, 14.3, 14.4).
class HttpIpLocationService implements IpLocationService {
  HttpIpLocationService({
    http.Client? client,
    Uri? endpoint,
    this.timeout = kIpLocationTimeout,
  }) : _client = client ?? http.Client(),
       endpoint = endpoint ?? Uri.https('ipwho.is', '/');

  final http.Client _client;
  final Uri endpoint;
  final Duration timeout;

  @override
  Future<Result<GeoPosition>> approximate({required bool userConsented}) async {
    if (!userConsented) {
      return left(
        const PermissionFailure(
          'Se requiere consentimiento para la ubicación por IP',
        ),
      );
    }
    if (endpoint.scheme != 'https') {
      return left(const UnsupportedFailure('Solo se admite HTTPS'));
    }
    try {
      final response = await _client.get(endpoint).timeout(timeout);
      if (response.statusCode != 200) {
        return left(const IoFailure('El servicio de IP no respondió'));
      }
      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic> || json['success'] == false) {
        return left(const IoFailure('Respuesta inválida del servicio de IP'));
      }
      final lat = json['latitude'];
      final lon = json['longitude'];
      if (lat is! num ||
          lon is! num ||
          !validateCoordinates(lat.toDouble(), lon.toDouble())) {
        return left(const UnknownFailure('Coordenadas de IP inválidas'));
      }
      return right(
        GeoPosition(
          latitude: lat.toDouble(),
          longitude: lon.toDouble(),
          source: PositionSource.ip,
        ),
      );
    } on TimeoutException {
      return left(const TimeoutFailure('Tiempo de espera agotado al consultar IP'));
    } on Object catch (e) {
      return left(UnknownFailure('Error en geolocalización por IP: $e'));
    }
  }
}
