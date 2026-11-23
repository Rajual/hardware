import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hardware/app/features_catalog.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/infra/service_locator.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';
import 'package:hardware/features/accelerometer/data/real_accelerometer_service.dart';
import 'package:hardware/features/accelerometer/domain/accelerometer_service.dart';
import 'package:hardware/features/light_sensor/data/real_light_sensor_service.dart';
import 'package:hardware/features/light_sensor/domain/light_sensor_service.dart';
import 'package:hardware/features/nfc/data/real_nfc_service.dart';
import 'package:hardware/features/nfc/domain/nfc_service.dart';
import 'package:hardware/features/storage/data/real_storage_service.dart';
import 'package:hardware/features/storage/domain/storage_service.dart';

void main() {
  late GetIt getIt;

  setUp(() {
    defaultHardwareRegistrar = registerCatalogDependencies;
    getIt = GetIt.asNewInstance();
  });

  Map<ComponentId, Availability> all(Availability a) => {
    for (final id in ComponentId.values) id: a,
  };

  test('registra siempre una implementación real por servicio', () {
    setupServiceLocator(
      locator: getIt,
      platform: AppPlatform.android,
      availability: all(Availability.available),
      installErrorHandlers: false,
      attachLifecycle: false,
    );
    expect(getIt<AccelerometerService>(), isA<RealAccelerometerService>());
    expect(getIt<LightSensorService>(), isA<RealLightSensorService>());
    expect(getIt<NfcService>(), isA<RealNfcService>());
    expect(getIt<StorageService>(), isA<RealStorageService>());
  });

  test(
    'la implementación registrada es siempre real, sin importar la '
    'plataforma (NFC/luz quedan a cargo del servicio real ante un fallo)',
    () {
      for (final platform in AppPlatform.values) {
        final locator = GetIt.asNewInstance();
        setupServiceLocator(
          locator: locator,
          platform: platform,
          availability: all(Availability.available),
          installErrorHandlers: false,
          attachLifecycle: false,
        );
        expect(
          locator<NfcService>(),
          isA<RealNfcService>(),
          reason: platform.name,
        );
        expect(
          locator<LightSensorService>(),
          isA<RealLightSensorService>(),
          reason: platform.name,
        );
        expect(
          locator<StorageService>(),
          isA<RealStorageService>(),
          reason: platform.name,
        );
      }
    },
  );

  test('updateAvailability cancela las suscripciones seguidas', () async {
    final registry = setupServiceLocator(
      locator: getIt,
      platform: AppPlatform.android,
      availability: all(Availability.available),
      installErrorHandlers: false,
      attachLifecycle: false,
    );
    var cancelled = false;
    final controller = StreamController<int>(onCancel: () => cancelled = true);
    registry.track(controller.stream.listen((_) {}));
    expect(getIt<AccelerometerService>(), isA<RealAccelerometerService>());

    await registry.updateAvailability(all(Availability.available));

    expect(cancelled, isTrue);
    // Sigue siendo real: no existe una implementación simulada a la que
    // cambiar.
    expect(getIt<AccelerometerService>(), isA<RealAccelerometerService>());
  });

  test('los errores globales se registran enmascarados', () {
    final logs = <String>[];
    final handler = FlutterError.onError;
    final restore = installGlobalErrorHandlers(sink: logs.add);
    FlutterError.onError!(
      FlutterErrorDetails(exception: Exception('fallo en 192.168.1.20')),
    );
    expect(logs.single, isNot(contains('192.168.1.20')));
    restore();
    expect(FlutterError.onError, handler);
  });
}
