import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hardware/app/app.dart';
import 'package:hardware/app/features_catalog.dart';
import 'package:hardware/core/foundation/service_locator.dart';

const _permissionChannel = MethodChannel(
  'flutter.baseflow.com/permissions/methods',
);
const _probesChannel = MethodChannel('hardware/probes');

void main() {
  setUp(() {
    defaultHardwareRegistrar = registerCatalogDependencies;
    // El arranque usa siempre PermissionGateway y DeviceHardwareProbe reales;
    // se responde a ambos canales de inmediato para que las consultas de
    // estado no dejen temporizadores pendientes en la prueba.
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_permissionChannel, (call) async {
      switch (call.method) {
        case 'checkPermissionStatus':
        case 'checkServiceStatus':
          return 1;
        default:
          return null;
      }
    });
    messenger.setMockMethodCallHandler(
      _probesChannel,
      (call) async => <String, dynamic>{},
    );
  });

  tearDown(() async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_permissionChannel, null);
    messenger.setMockMethodCallHandler(_probesChannel, null);
    await resetServiceLocator();
  });

  testWidgets('arranca y muestra el menú principal', (tester) async {
    setupServiceLocator(installErrorHandlers: false, attachLifecycle: false);

    await tester.pumpWidget(const ShowcaseApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Biometría'), findsOneWidget);
  });
}
