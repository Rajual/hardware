import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/domain/entities/learning/challenge.dart';
import 'package:hardware/domain/rules/learning/distance_rules.dart';
import 'package:hardware/domain/rules/learning/learning_constants.dart';
import 'package:hardware/domain/rules/learning/trail_rules.dart';

final _cfg = ExploreConfig(numRuns: 100);

/// Coordenada con resolución de 1e-3 grados.
class _Coord {
  const _Coord(this.lat, this.lon);
  final double lat;
  final double lon;
}

class _Fix {
  const _Fix(this.lat, this.lon, this.accuracy);
  final double lat;
  final double lon;
  final double accuracy;
  bool get valid => accuracy <= kMaxFixAccuracyMeters;
}

_Coord _coord(int latCode, int lonCode) =>
    _Coord((latCode - 90000) / 1000, (lonCode - 180000) / 1000);

double _h(_Coord a, _Coord b) => haversineMeters(a.lat, a.lon, b.lat, b.lon);

// Códigos para fixes cercanos: 2001 * 2001 * 60 combinaciones.
const int _fixCodeCount = 2001 * 2001 * 60;

/// Decodifica un fix cerca de (lat, lon) base, con desplazamiento máximo de
/// 0.1 grados y precisión de 0 a 59 m (los mayores a 30 m son inválidos).
_Fix _decodeFix(int code, {double baseLat = 10, double baseLon = -70}) {
  final latI = code % 2001;
  final lonI = (code ~/ 2001) % 2001;
  final acc = (code ~/ (2001 * 2001)) % 60;
  return _Fix(
    baseLat + (latI - 1000) * 1e-4,
    baseLon + (lonI - 1000) * 1e-4,
    acc.toDouble(),
  );
}

/// Fix que permanece a menos de ~330 m del origen (±0.003 grados).
_Fix _decodeNearFix(int code, double baseLat, double baseLon) {
  final latI = code % 601;
  final lonI = (code ~/ 601) % 601;
  final acc = (code ~/ (601 * 601)) % 60;
  return _Fix(
    baseLat + (latI - 300) * 1e-5,
    baseLon + (lonI - 300) * 1e-5,
    acc.toDouble(),
  );
}

const int _nearCodeCount = 601 * 601 * 60;

void main() {
  // Feature: interactive-hardware-demos, Property 9: Haversine es una distancia válida
  // Validates: Requirements 3.1, 3.2
  Glados3(
    any.intInRange(0, 180001),
    any.intInRange(0, 360001),
    any.list(any.intInRange(0, 180001 * 2)),
    _cfg,
  ).test('Property 9: haversine es una distancia válida', (
    latCode,
    lonCode,
    others,
  ) {
    final a = _coord(latCode, lonCode);
    // Deriva b y c de la lista de códigos, o de a si faltan.
    final bCode = others.isNotEmpty ? others[0] : 0;
    final cCode = others.length > 1 ? others[1] : 0;
    final b = _coord(bCode % 180001, (bCode * 7919) % 360001);
    final c = _coord(cCode % 180001, (cCode * 104729) % 360001);

    ft.expect(_h(a, a), 0);
    final ab = _h(a, b);
    ft.expect(ab >= 0, isTrue);
    ft.expect(ab, _h(b, a));
    // Desigualdad triangular con tolerancia de 1e-6 m.
    ft.expect(_h(a, c) <= ab + _h(b, c) + 1e-6, isTrue);
    ft.expect(ab <= math.pi * kEarthRadiusMeters + 1e-6, isTrue);
  });

  // Feature: interactive-hardware-demos, Property 10: Acumulación de distancia con filtro de precisión
  // Validates: Requirements 3.3, 3.4, 3.5
  Glados(any.list(any.intInRange(0, _fixCodeCount)), _cfg).test(
    'Property 10: acumulación de distancia con filtro de precisión',
    (codes) {
      final fixes = codes.map(_decodeFix).toList();

      // Modelo de referencia: suma entre fixes válidos consecutivos.
      var expected = 0.0;
      _Fix? last;
      for (final f in fixes.where((f) => f.valid)) {
        if (last != null) {
          expected += haversineMeters(last.lat, last.lon, f.lat, f.lon);
        }
        last = f;
      }

      final acc = DistanceAccumulator();
      StepDetector<FixObservation> detector = const WalkDetector();
      var previous = 0.0;
      var done = false;
      for (final f in fixes) {
        final obs = acc.add(
          latitude: f.lat,
          longitude: f.lon,
          accuracyMeters: f.accuracy,
        );
        ft.expect(acc.totalMeters >= previous, isTrue);
        previous = acc.totalMeters;
        final adv = detector.advance(obs, DateTime.utc(2024));
        detector = adv.next;
        done = adv.done;
      }
      ft.expect(acc.totalMeters, closeTo(expected, 1e-6));
      ft.expect(
        acc.discardedCount,
        fixes.where((f) => !f.valid).length,
      );
      if (fixes.isNotEmpty) {
        // El paso se completa si y solo si el total alcanza 20 m.
        ft.expect(done, acc.totalMeters >= kWalkTargetMeters);
      }

      // Intercalar fixes imprecisos no cambia el total.
      final noisy = DistanceAccumulator();
      for (final f in fixes) {
        noisy.add(
          latitude: f.lat + 0.05,
          longitude: f.lon + 0.05,
          accuracyMeters: kMaxFixAccuracyMeters + 1,
        );
        noisy.add(
          latitude: f.lat,
          longitude: f.lon,
          accuracyMeters: f.accuracy,
        );
      }
      ft.expect(noisy.totalMeters, closeTo(acc.totalMeters, 1e-6));
    },
  );

  // Feature: interactive-hardware-demos, Property 20: Rastro relativo acotado
  // Validates: Requirements 9.5, 9.7
  Glados3(
    any.list(any.intInRange(0, _nearCodeCount)),
    any.intInRange(-60, 61),
    any.intInRange(-179, 180),
    _cfg,
  ).test('Property 20: rastro relativo acotado', (codes, baseLat, baseLon) {
    _checkTrail(codes, baseLat.toDouble(), baseLon.toDouble());
  });

  test('Property 20: con más de 200 fixes conserva los 200 más recientes', () {
    final codes = List<int>.generate(
      450,
      (i) => (i * 7919 + 13) % _nearCodeCount,
    );
    // Fuerza precisión válida en todos para superar el máximo de puntos.
    final valid = codes.map((c) => c % (601 * 601)).toList();
    _checkTrail(valid, 4.6, -74.1);
    final trail = RelativeTrail();
    for (final c in valid) {
      final f = _decodeNearFix(c, 4.6, -74.1);
      trail.add(
        latitude: f.lat,
        longitude: f.lon,
        accuracyMeters: f.accuracy,
      );
    }
    ft.expect(trail.length, kTrailMaxPoints);
  });
}

void _checkTrail(List<int> codes, double baseLat, double baseLon) {
  final fixes = codes.map((c) => _decodeNearFix(c, baseLat, baseLon)).toList();
  final trail = RelativeTrail();
  final accepted = <_Fix>[];
  for (final f in fixes) {
    final ok = trail.add(
      latitude: f.lat,
      longitude: f.lon,
      accuracyMeters: f.accuracy,
    );
    ft.expect(ok, f.valid);
    if (ok) accepted.add(f);
  }

  ft.expect(trail.length, math.min(accepted.length, kTrailMaxPoints));
  if (accepted.isEmpty) {
    ft.expect(trail.isEmpty, isTrue);
    return;
  }
  // Los puntos conservados son los más recientes.
  final kept = accepted.length > kTrailMaxPoints
      ? accepted.sublist(accepted.length - kTrailMaxPoints)
      : accepted;
  final origin = accepted.first;
  final points = trail.points;
  if (accepted.length <= kTrailMaxPoints) {
    // El primer punto es el origen (0, 0).
    ft.expect(points.first, const TrailPoint(0, 0));
  }
  for (var i = 0; i < points.length; i++) {
    final expected = i == 0 && accepted.length <= kTrailMaxPoints
        ? const TrailPoint(0, 0)
        : projectToMeters(
            latitude: kept[i].lat,
            longitude: kept[i].lon,
            originLatitude: origin.lat,
            originLongitude: origin.lon,
          );
    ft.expect(points[i].x, closeTo(expected.x, 1e-6));
    ft.expect(points[i].y, closeTo(expected.y, 1e-6));
  }
  // Distancia euclidiana consecutiva vs haversine (< 1 km).
  for (var i = 1; i < points.length; i++) {
    final dx = points[i].x - points[i - 1].x;
    final dy = points[i].y - points[i - 1].y;
    final euclid = math.sqrt(dx * dx + dy * dy);
    final hav = haversineMeters(
      kept[i - 1].lat,
      kept[i - 1].lon,
      kept[i].lat,
      kept[i].lon,
    );
    ft.expect(hav < 1000, isTrue);
    // Error relativo < 1 %, con 5 cm de holgura absoluta para saltos de
    // pocos centímetros donde la proyección local no es comparable.
    ft.expect((euclid - hav).abs() <= 0.01 * hav + 0.05, isTrue);
  }
}
