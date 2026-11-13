import 'package:equatable/equatable.dart';

class AccelSample extends Equatable {
  const AccelSample({
    required this.x,
    required this.y,
    required this.z,
    required this.at,
  });

  final double x;
  final double y;
  final double z;
  final DateTime at;

  @override
  List<Object?> get props => [x, y, z, at];
}
