import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_test/flutter_test.dart' hide expect, test, group;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/platform/availability_resolver.dart';
import 'package:hardware/core/platform/platform_selector.dart';
import 'package:hardware/core/platform/support_matrix.dart';
import 'package:hardware/domain/entities/availability.dart';
import 'package:hardware/domain/entities/component_id.dart';

final _cfg = ExploreConfig(numRuns: 100);

extension _Gens on Any {
  Generator<Availability> get availability => choose(Availability.values);
  Generator<ProbeOutcome> get probeOutcome => choose(ProbeOutcome.values);
}

Availability _expected(Availability matrix, ProbeOutcome probe) {
  if (probe != ProbeOutcome.ok || matrix == Availability.unsupported) {
    return Availability.unsupported;
  }
  return matrix;
}

HardwareProbe _probeFor(ProbeOutcome outcome) {
  switch (outcome) {
    case ProbeOutcome.ok:
    case ProbeOutcome.noHardware:
      return () async => outcome;
    case ProbeOutcome.threw:
      return () async => throw StateError('sonda fallida');
    case ProbeOutcome.timedOut:
      return () => Completer<ProbeOutcome>().future;
  }
}

void main() {
  // Feature: native-hardware-showcase-app, Property 4: Resolución de disponibilidad sin hardware real
  // Validates: Requirements 2.3, 2.4, 2.5
  Glados2(any.availability, any.probeOutcome, _cfg).test(
    'Property 4: resolve es unsupported salvo sonda ok y matriz soportada',
    (matrixValue, probe) {
      final result = resolve(matrixValue: matrixValue, probe: probe);
      ft.expect(result, _expected(matrixValue, probe));
      const soportado = Availability.unsupported;
      if (probe == ProbeOutcome.ok && matrixValue != soportado) {
        ft.expect(result, matrixValue);
      } else {
        ft.expect(result, soportado);
      }
    },
  );

  // Feature: native-hardware-showcase-app, Property 4: Resolución de disponibilidad sin hardware real
  // Validates: Requirements 2.3, 2.4, 2.5
  Glados(any.list(any.probeOutcome), ExploreConfig(numRuns: 100)).test(
    'Property 4: resolveAll resuelve cada componente de forma independiente',
    (outcomes) {
      const ids = ComponentId.values;
      ProbeOutcome outcomeAt(int i) =>
          outcomes.isEmpty ? ProbeOutcome.ok : outcomes[i % outcomes.length];

      final probes = <ComponentId, HardwareProbe>{
        for (var i = 0; i < ids.length; i++) ids[i]: _probeFor(outcomeAt(i)),
      };

      return resolveAll(
        platform: AppPlatform.android,
        probes: probes,
        timeout: const Duration(milliseconds: 5),
      ).then((result) {
        ft.expect(result.keys.toSet(), ids.toSet());
        for (var i = 0; i < ids.length; i++) {
          final matrixValue = supportMatrix[ids[i]]![AppPlatform.android]!;
          ft.expect(
            result[ids[i]],
            _expected(matrixValue, outcomeAt(i)),
            reason: 'componente ${ids[i]}',
          );
        }
      });
    },
  );

  group('SupportMatrix', () {
    test(
      'tiene entrada para las 21 x 6 celdas, solo available/unsupported',
      () {
        ft.expect(ComponentId.values.length, 21);
        ft.expect(AppPlatform.values.length, 6);
        ft.expect(supportMatrix.length, 21);
        for (final id in ComponentId.values) {
          ft.expect(supportMatrix.containsKey(id), isTrue, reason: '$id');
          for (final platform in AppPlatform.values) {
            ft.expect(
              supportMatrix[id]!.containsKey(platform),
              isTrue,
              reason: '$id x $platform',
            );
            ft.expect(
              supportMatrix[id]![platform],
              anyOf(Availability.available, Availability.unsupported),
              reason: '$id x $platform',
            );
          }
          ft.expect(supportMatrix[id]!.length, 6, reason: '$id');
        }
      },
    );

    test('en Android los 21 componentes están disponibles', () {
      for (final id in ComponentId.values) {
        ft.expect(
          supportMatrix[id]![AppPlatform.android],
          Availability.available,
          reason: '$id en Android',
        );
      }
    });
  });

  group('currentPlatform', () {
    test('web devuelve web sin importar la plataforma de destino', () {
      for (final target in TargetPlatform.values) {
        ft.expect(
          currentPlatform(isWeb: true, target: target),
          AppPlatform.web,
        );
      }
    });

    test('fuera de web mapea cada plataforma de destino', () {
      const expected = {
        TargetPlatform.android: AppPlatform.android,
        TargetPlatform.iOS: AppPlatform.ios,
        TargetPlatform.macOS: AppPlatform.macos,
        TargetPlatform.windows: AppPlatform.windows,
        TargetPlatform.linux: AppPlatform.linux,
      };
      expected.forEach((target, platform) {
        ft.expect(currentPlatform(isWeb: false, target: target), platform);
      });
    });

    test('las seis plataformas son alcanzables', () {
      final reached = <AppPlatform>{
        currentPlatform(isWeb: true, target: TargetPlatform.android),
        for (final t in TargetPlatform.values)
          currentPlatform(isWeb: false, target: t),
      };
      ft.expect(reached, AppPlatform.values.toSet());
    });
  });

  group('resolveAll', () {
    test('sin sondas conserva la matriz y una sonda que lanza solo afecta a su '
        'propio componente', () async {
      final result = await resolveAll(
        platform: AppPlatform.android,
        probes: {ComponentId.camera: _probeFor(ProbeOutcome.threw)},
      );
      ft.expect(result[ComponentId.camera], Availability.unsupported);
      ft.expect(
        result[ComponentId.gps],
        supportMatrix[ComponentId.gps]![AppPlatform.android],
      );
    });
  });
}
