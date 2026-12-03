import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/bloc/permission_flow_bloc.dart';
import 'package:hardware/core/platform/permission_gateway.dart';
import 'package:hardware/features/home/domain/card_rules.dart';
import 'package:hardware/features/home/domain/hardware_card_model.dart';

final _cfg = ExploreConfig(numRuns: 100);

extension _Gens on Any {
  Generator<Availability> get availability => choose(Availability.values);
  Generator<PermissionState> get permissionState =>
      choose(PermissionState.values);
}

bool _grantedLike(PermissionState s) =>
    s == PermissionState.granted || s == PermissionState.notRequired;

void main() {
  Glados3(any.letterOrDigits, any.availability, any.permissionState, _cfg).test(
    'cardLabel contiene los tres textos y <= 80 caracteres',
    (shortName, availability, permission) {
      final suffix =
          ', ${availabilityText(availability)}, ${permissionText(permission)}';
      // Nombre corto y nombre largo (fuerza el recorte).
      for (final name in [shortName, shortName.padRight(200, 'x')]) {
        final label = cardLabel(
          HardwareCardModel(
            id: ComponentId.values.first,
            name: name,
            availability: availability,
            permission: permission,
          ),
        );
        ft.expect(label.length, lessThanOrEqualTo(maxCardLabelLength));
        ft.expect(label, contains(availabilityText(availability)));
        ft.expect(label, contains(permissionText(permission)));
        if (name.length <= maxCardLabelLength - suffix.length) {
          ft.expect(label, contains(name));
        }
      }
    },
  );

  Glados(any.availability, _cfg).test(
    'canOpenDemo sii available; si no, motivo no vacío',
    (availability) {
      final expected = availability == Availability.available;
      ft.expect(canOpenDemo(availability), expected);
      final reason = demoBlockedReason(availability);
      if (expected) {
        ft.expect(reason, isNull);
      } else {
        ft.expect(reason, isNotNull);
        ft.expect(reason!, isNotEmpty);
      }
    },
  );

  Glados(any.availability, _cfg).test(
    'availabilityText nunca contiene "Simulado"',
    (availability) {
      ft.expect(availabilityText(availability), isNot(contains('Simulado')));
    },
  );

  Glados3(any.permissionState, any.bool, any.permissionState, _cfg).test(
    'decisión del flujo de permisos',
    (state, accepts, osResponse) {
      final o = permissionFlow(state, accepts, osResponse);

      // El diálogo se muestra sii el estado no es granted/notRequired.
      ft.expect(o.showRationale, !_grantedLike(state));

      if (_grantedLike(state)) {
        ft.expect(o.systemRequests, 0);
        ft.expect(o.startDemo, isTrue);
        return;
      }
      if (!accepts) {
        ft.expect(o.systemRequests, 0);
        ft.expect(o.returnToMenu, isTrue);
        ft.expect(o.startDemo, isFalse);
        return;
      }
      ft.expect(o.systemRequests, 1);
      ft.expect(o.returnToMenu, isFalse);
      ft.expect(o.startDemo, _grantedLike(osResponse));
      ft.expect(o.offerRetry, osResponse == PermissionState.denied);
      ft.expect(
        o.offerOpenSettings,
        osResponse == PermissionState.permanentlyDenied,
      );
      // Abrir ajustes no ofrece reintento.
      if (o.offerOpenSettings) ft.expect(o.offerRetry, isFalse);
      ft.expect(
        o.showWarning,
        osResponse == PermissionState.restricted ||
            osResponse == PermissionState.limited,
      );
    },
  );

  Glados(any.list(any.bool), _cfg).test(
    'incomplete sii algún fallo y se intentan todos los archivos',
    (successes) {
      final results = [
        for (var i = 0; i < successes.length; i++)
          DeletionResult(path: 'file_$i', success: successes[i]),
      ];
      final report = deletionReport(results);
      final anyFailed = successes.any((s) => !s);

      ft.expect(
        report.status,
        anyFailed ? DeletionStatus.incomplete : DeletionStatus.complete,
      );
      ft.expect(report.attempted, results.length);
      ft.expect(report.failed, [
        for (final r in results)
          if (!r.success) r.path,
      ]);
    },
  );
}
