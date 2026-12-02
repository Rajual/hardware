import 'package:equatable/equatable.dart';

/// Estado de la demo de refresco de pantalla (Req. 7.11).
class RefreshRateState extends Equatable {
  const RefreshRateState({this.hz = 0});

  /// Tasa de refresco en Hz; 0 mientras no hay datos.
  final double hz;

  @override
  List<Object?> get props => [hz];
}
