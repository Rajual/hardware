import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hardware/domain/rules/learning/trail_rules.dart';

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

/// Rastro relativo de GPS, solo en memoria (Req. 9.5–9.8, 17.3–17.5).
///
/// El origen absoluto vive en campos privados de [RelativeTrail] y se
/// descarta en [clear], [disable] y [close]. Los cubits vivos se registran
/// para que "Borrar datos de la demo" pueda vaciarlos con [clearAllLive].
class TrailCubit extends Cubit<TrailState> {
  TrailCubit() : super(const TrailState()) {
    _live.add(this);
  }

  static final Set<TrailCubit> _live = <TrailCubit>{};

  /// Vacía el rastro de todas las demos abiertas y devuelve cuántos tenían
  /// puntos (Req. 17.6).
  static int clearAllLive() {
    var cleared = 0;
    for (final cubit in List<TrailCubit>.of(_live)) {
      if (cubit.state.points.isNotEmpty) cleared++;
      cubit.clear();
    }
    return cleared;
  }

  final RelativeTrail _trail = RelativeTrail();
  int _version = 0;

  /// Activa el rastro. La vista debe haber mostrado antes el aviso de
  /// privacidad (Req. 9.6, 17.4).
  void enable() {
    if (isClosed || state.enabled) return;
    emit(TrailState(enabled: true, version: ++_version));
  }

  /// Desactiva el rastro y elimina todos sus puntos.
  void disable() {
    if (isClosed) return;
    _trail.clear();
    emit(TrailState(version: ++_version));
  }

  /// Elimina todos los puntos sin cambiar si está activado (Req. 17.5).
  void clear() {
    if (isClosed) return;
    _trail.clear();
    emit(TrailState(enabled: state.enabled, version: ++_version));
  }

  /// Añade un fix si el rastro está activado. Las coordenadas se convierten
  /// a metros relativos y no se conservan en el estado.
  void addFix({
    required double latitude,
    required double longitude,
    required double accuracy,
  }) {
    if (isClosed || !state.enabled) return;
    final added = _trail.add(
      latitude: latitude,
      longitude: longitude,
      accuracyMeters: accuracy,
    );
    if (!added) return;
    emit(TrailState(enabled: true, points: _trail.points, version: ++_version));
  }

  @override
  Future<void> close() {
    _live.remove(this);
    _trail.clear();
    return super.close();
  }
}
