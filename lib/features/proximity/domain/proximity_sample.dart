import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// Muestra enriquecida del sensor de proximidad y su fusión física.
///
/// Combina la lectura directa del sensor de proximidad (`TYPE_PROXIMITY`,
/// p. ej. infrarrojo o virtual `ProToS`) con la oclusión óptica por sombra
/// (`TYPE_LIGHT`) y el ángulo de elevación hacia la oreja (`TYPE_ACCELEROMETER`).
class ProximitySample extends Equatable {
  const ProximitySample({
    required this.near,
    this.rawNear = false,
    this.opticalNear = false,
    this.distanceCm = 5.0,
    this.maxRangeCm = 5.0,
    this.proximityFraction = 0.0,
    this.lux,
    this.baselineLux,
    this.occlusionFraction = 0.0,
    this.tiltDegrees,
    this.isVirtual = false,
    this.sensorName = 'Sensor de proximidad',
  });

  /// Construye una muestra a partir de un valor booleano simple (retrocompatible).
  factory ProximitySample.fromBool(bool near, {double maxRangeCm = 5.0}) =>
      ProximitySample(
        near: near,
        rawNear: near,
        distanceCm: near ? 0.0 : maxRangeCm,
        maxRangeCm: maxRangeCm,
        proximityFraction: near ? 1.0 : 0.0,
      );

  /// Construye una muestra desde un evento crudo del `EventChannel('hardware/proximity')`.
  factory ProximitySample.fromDynamic(Object? raw) {
    if (raw is ProximitySample) return raw;
    if (raw is bool) return ProximitySample.fromBool(raw);
    if (raw is Map) {
      double? numOrNull(Object? v) =>
          v is num && v.isFinite ? v.toDouble() : null;
      final maxRange = (numOrNull(raw['maxRangeCm']) ?? 5.0).clamp(0.5, 100.0);
      final rawNear = raw['rawNear'] == true;
      final opticalNear = raw['opticalNear'] == true;
      final near = raw['near'] == true || rawNear || opticalNear;
      final occ = (numOrNull(raw['occlusionFraction']) ?? 0.0).clamp(0.0, 1.0);
      final frac =
          (numOrNull(raw['proximityFraction']) ??
                  (near ? math.max(0.75, occ) : occ))
              .clamp(0.0, 1.0);
      final dist =
          (numOrNull(raw['distanceCm']) ?? (maxRange * (1.0 - frac))).clamp(
            0.0,
            maxRange,
          );
      final nameRaw = raw['sensorName'];
      final sensorName = nameRaw is String && nameRaw.trim().isNotEmpty
          ? nameRaw.trim()
          : 'Sensor de proximidad';

      return ProximitySample(
        near: near,
        rawNear: rawNear,
        opticalNear: opticalNear,
        distanceCm: dist,
        maxRangeCm: maxRange,
        proximityFraction: frac,
        lux: numOrNull(raw['lux']),
        baselineLux: numOrNull(raw['baselineLux']),
        occlusionFraction: occ,
        tiltDegrees: numOrNull(raw['tiltDegrees']),
        isVirtual: raw['isVirtual'] == true,
        sensorName: sensorName,
      );
    }
    return ProximitySample.fromBool(false);
  }

  /// `true` si se detecta un objeto cercano (por sensor directo o sombra óptica).
  final bool near;

  /// `true` si el driver `TYPE_PROXIMITY` nativo reportó cercanía.
  final bool rawNear;

  /// `true` si la caída brusca de luz ambiental indica oclusión por mano/objeto.
  final bool opticalNear;

  /// Distancia estimada en centímetros (`0.0` a [maxRangeCm]).
  final double distanceCm;

  /// Alcance máximo del sensor en centímetros (habitualmente `5.0 cm`).
  final double maxRangeCm;

  /// Nivel continuo de acercamiento entre `0.0` (lejos) y `1.0` (contacto/cerca).
  final double proximityFraction;

  /// Iluminancia actual en lux (`null` si el dispositivo no reporta luz).
  final double? lux;

  /// Iluminancia ambiental base sin sombra en lux.
  final double? baselineLux;

  /// Porcentaje de sombra/oclusión óptica entre `0.0` y `1.0`.
  final double occlusionFraction;

  /// Ángulo de inclinación vertical del teléfono (`0°` plano a `90°` vertical).
  final double? tiltDegrees;

  /// `true` si el sensor es virtual (p. ej. Samsung `ProToS` / `Ear Hover`).
  final bool isVirtual;

  /// Nombre reportado por el hardware del dispositivo.
  final String sensorName;

  /// `true` cuando el ángulo de inclinación corresponde al gesto de llamada (`>= 45°`).
  bool get isCallGestureAngle => (tiltDegrees ?? 0.0) >= 45.0;

  /// Descripción legible de la fuente que activó la detección.
  String get activeSourceLabel {
    if (rawNear && opticalNear) {
      return 'Fusión activa: Sensor nativo + Sombra óptica';
    }
    if (rawNear) {
      return 'Activado por sensor de proximidad nativo';
    }
    if (opticalNear) {
      return 'Activado por oclusión óptica (sombra en borde superior)';
    }
    return 'Sin oclusión detectada';
  }

  /// Recalcula la oclusión usando una referencia de luz base personalizada.
  ProximitySample withCustomBaseline(double? customBaseline) {
    final currentLux = lux;
    if (customBaseline == null || currentLux == null || customBaseline < 5.0) {
      return this;
    }
    final drop = ((customBaseline - currentLux) / customBaseline).clamp(
      0.0,
      1.0,
    );
    final optNear =
        drop >= 0.60 || (customBaseline >= 15.0 && currentLux <= 5.0);
    final isNear = rawNear || optNear;
    final frac = rawNear
        ? 1.0
        : (optNear ? math.max(0.75, drop) : math.min(0.95, drop));
    final dist = rawNear
        ? 0.0
        : (maxRangeCm * (1.0 - frac)).clamp(0.0, maxRangeCm);

    return ProximitySample(
      near: isNear,
      rawNear: rawNear,
      opticalNear: optNear,
      distanceCm: dist,
      maxRangeCm: maxRangeCm,
      proximityFraction: frac,
      lux: currentLux,
      baselineLux: customBaseline,
      occlusionFraction: drop,
      tiltDegrees: tiltDegrees,
      isVirtual: isVirtual,
      sensorName: sensorName,
    );
  }

  @override
  List<Object?> get props => [
    near,
    rawNear,
    opticalNear,
    distanceCm,
    maxRangeCm,
    proximityFraction,
    lux,
    baselineLux,
    occlusionFraction,
    tiltDegrees,
    isVirtual,
    sensorName,
  ];
}
