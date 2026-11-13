import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart' hide expect;
import 'package:flutter_test/flutter_test.dart' as ft show expect;
import 'package:glados/glados.dart'
    hide any, group, test, setUp, setUpAll, tearDown, tearDownAll, expect;
import 'package:glados/glados.dart' as g show any;
import 'package:hardware/data/permissions/permission_mapping.dart';
import 'package:hardware/data/permissions/real_permission_gateway.dart';
import 'package:hardware/domain/entities/permission_state.dart';
import 'package:hardware/domain/rules/card_rules.dart';
import 'package:hardware/domain/services/permission_gateway.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:permission_handler_platform_interface/permission_handler_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

final _cfg = ExploreConfig(numRuns: 100);

class _MockPermissionHandlerPlatform extends Mock
    with MockPlatformInterfaceMixin
    implements PermissionHandlerPlatform {}

extension _Gens on Any {
  Generator<PermissionStatus> get pluginStatus =>
      choose(PermissionStatus.values);
  Generator<AppPermission> get appPermission => choose(AppPermission.values);
  Generator<TargetPlatform> get desktopPlatform => choose(const [
    TargetPlatform.macOS,
    TargetPlatform.windows,
    TargetPlatform.linux,
  ]);
}

void main() {
  // Feature: native-hardware-showcase-app, Property 21: El mapeo de estados de permiso es total e inyectivo
  // Validates: Requirements 12.1, 16.2
  Glados2(g.any.pluginStatus, g.any.pluginStatus, _cfg).test(
    'Property 21: el mapeo está definido y estados de dominio distintos '
    'tienen etiquetas distintas',
    (a, b) {
      final stateA = mapPermissionStatus(a);
      final stateB = mapPermissionStatus(b);
      // Total: siempre hay un estado de dominio con etiqueta no vacía.
      ft.expect(PermissionState.values, contains(stateA));
      ft.expect(permissionStateLabel(stateA), isNotEmpty);
      ft.expect(permissionText(stateA), isNotEmpty);
      // Inyectivo sobre etiquetas: estados distintos => textos distintos.
      if (stateA != stateB) {
        ft.expect(
          permissionStateLabel(stateA),
          isNot(permissionStateLabel(stateB)),
        );
        ft.expect(permissionText(stateA), isNot(permissionText(stateB)));
      }
    },
  );

  // Feature: native-hardware-showcase-app, Property 23: Web y escritorio devuelven "no requerido" para permisos no gestionados
  // Validates: Requirements 12.15
  Glados2(
    g.any.appPermission,
    g.any.desktopPlatform,
    _cfg,
  ).test('Property 23: Web y escritorio devuelven notRequired', (
    permission,
    desktop,
  ) async {
    final web = RealPermissionGateway(
      isWeb: true,
      platform: TargetPlatform.android,
    );
    final desk = RealPermissionGateway(isWeb: false, platform: desktop);
    for (final gateway in [web, desk]) {
      ft.expect(await gateway.status(permission), PermissionState.notRequired);
      ft.expect(await gateway.request(permission), PermissionState.notRequired);
    }
  });

  group('RealPermissionGateway (Android, plugin simulado)', () {
    late _MockPermissionHandlerPlatform platform;
    late PermissionHandlerPlatform original;
    late RealPermissionGateway gateway;

    setUpAll(() {
      registerFallbackValue(Permission.camera);
      registerFallbackValue(<Permission>[]);
    });

    setUp(() {
      original = PermissionHandlerPlatform.instance;
      platform = _MockPermissionHandlerPlatform();
      PermissionHandlerPlatform.instance = platform;
      gateway = RealPermissionGateway(
        isWeb: false,
        platform: TargetPlatform.android,
      );
    });

    tearDown(() => PermissionHandlerPlatform.instance = original);

    void stubStatus(PermissionStatus s) => when(
      () => platform.checkPermissionStatus(any()),
    ).thenAnswer((_) async => s);

    void stubRequest(PermissionStatus s) => when(
      () => platform.requestPermissions(any()),
    ).thenAnswer((_) async => {Permission.camera: s});

    final cases = {
      PermissionStatus.granted: PermissionState.granted,
      PermissionStatus.denied: PermissionState.denied,
      PermissionStatus.permanentlyDenied: PermissionState.permanentlyDenied,
    };

    for (final entry in cases.entries) {
      test('consultar ${entry.key.name} => ${entry.value.name}', () async {
        stubStatus(entry.key);
        ft.expect(await gateway.status(AppPermission.camera), entry.value);
      });

      test('solicitar ${entry.key.name} => ${entry.value.name}', () async {
        stubRequest(entry.key);
        ft.expect(await gateway.request(AppPermission.camera), entry.value);
      });
    }

    test('abrir ajustes devuelve éxito cuando el sistema los abre', () async {
      when(() => platform.openAppSettings()).thenAnswer((_) async => true);
      final result = await gateway.openSettings();
      ft.expect(result.isRight(), isTrue);
      verify(() => platform.openAppSettings()).called(1);
    });

    test('abrir ajustes devuelve fallo cuando no se pueden abrir', () async {
      when(() => platform.openAppSettings()).thenAnswer((_) async => false);
      final result = await gateway.openSettings();
      ft.expect(result.isLeft(), isTrue);
    });

    test(
      'permiso no gestionado (NFC) es notRequired sin llamar al plugin',
      () async {
        ft.expect(
          await gateway.status(AppPermission.nfc),
          PermissionState.notRequired,
        );
        verifyNever(() => platform.checkPermissionStatus(any()));
      },
    );
  });
}
