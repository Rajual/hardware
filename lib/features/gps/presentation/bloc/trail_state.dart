import 'package:equatable/equatable.dart';
import 'package:hardware/features/gps/domain/trail_rules.dart';

/// Estado público del rastro: solo metros relativos al primer punto válido.
///
/// Nunca contiene latitud ni longitud absolutas (Req. 9.5, 17.3).
class TrailState extends Equatable {
  const TrailState({
    this.enabled = false,
    this.points = const <TrailPoint>[],
    this.version = 0,
  });

  /// Desactivado por defecto (Req. 9.6).
  final bool enabled;

  /// Puntos en metros (x al este, y al norte); máximo `kTrailMaxPoints`.
  final List<TrailPoint> points;

  /// Cambia con cada modificación de [points].
  final int version;

  @override
  List<Object?> get props => [enabled, version];
}
