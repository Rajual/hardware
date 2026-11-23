import 'package:equatable/equatable.dart';

enum PositionSource { gps, ip }

class GeoPosition extends Equatable {
  const GeoPosition({
    required this.latitude,
    required this.longitude,
    required this.source,
    this.altitude = 0,
    this.speed = 0,
    this.accuracy = 0,
  });

  final double latitude;
  final double longitude;
  final double altitude;
  final double speed;
  final double accuracy;
  final PositionSource source;

  @override
  List<Object?> get props => [
    latitude,
    longitude,
    altitude,
    speed,
    accuracy,
    source,
  ];
}
