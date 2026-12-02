import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/app/app.dart';
import 'package:hardware/app/features_catalog.dart';
import 'package:hardware/core/foundation/service_locator.dart';

import '../support/isolation.dart';

const _permissionChannel = 'flutter.baseflow.com/permissions/methods';
const _probesChannel = 'hardware/probes';

void main() {
  setUp(() {
    defaultHardwareRegistrar = registerCatalogDependencies;
  });

  tearDown(resetServiceLocator);

  testWidgets('el arranque no solicita permisos ni usa la red', (tester) async {
    final guard = installIsolation(
      [_permissionChannel, _probesChannel],
      handlers: {
        // Solo se permiten consultas de estado; `requestPermissions` no.
        _permissionChannel: (call) async {
          if (call.method == 'requestPermissions') {
            throw PlatformException(code: 'request-at-startup');
          }
          return <int, int>{};
        },
        _probesChannel: (call) async => <String, dynamic>{},
      },
    );

    setupServiceLocator(installErrorHandlers: false, attachLifecycle: false);
    await tester.pumpWidget(const ShowcaseApp());
    await tester.pump(const Duration(milliseconds: 200));

    expect(guard.log.count(_permissionChannel, 'requestPermissions'), 0);
    expect(guard.violations, isEmpty);
  });

  test('los canales sin manejador fallan', () async {
    final guard = installIsolation(['test/unhandled']);
    await expectLater(
      const MethodChannel('test/unhandled').invokeMethod<void>('ping'),
      throwsA(anything),
    );
    expect(guard.violations, hasLength(1));
  });

  test('el acceso a red falla', () {
    installIsolation(const []);
    expect(() => HttpClient(), throwsA(isA<NetworkAccessError>()));
  });
}
