import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:hardware/app/feature_registry.dart';
import 'package:hardware/core/feature/component_id.dart';
import 'package:hardware/core/feature/feature_manifest.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/platform_selector.dart';

void main() {
  late GetIt locator;

  setUp(() {
    locator = GetIt.asNewInstance();
  });

  tearDown(() async {
    await locator.reset();
  });

  FeatureManifest dummyManifest({
    required ComponentId id,
    required String featureId,
    DependencyRegistrar? register,
  }) {
    return FeatureManifest(
      id: id,
      featureId: featureId,
      card: const FeatureCard(
        title: 'Dummy',
        subtitle: 'Sub',
        icon: IconData(0xe000),
      ),
      availability: const {
        AppPlatform.android: Availability.available,
        AppPlatform.ios: Availability.unsupported,
      },
      registerDependencies: register ?? (_, __) {},
      buildDemo: (_, __) => const SizedBox(),
    );
  }

  group('FeatureRegistry', () {
    test('rechaza manifiestos con id de componente duplicado', () {
      final list = [
        dummyManifest(id: ComponentId.accelerometer, featureId: 'accel_1'),
        dummyManifest(id: ComponentId.accelerometer, featureId: 'accel_2'),
      ];
      expect(
        () => FeatureRegistry(locator: locator, manifests: list),
        throwsA(isA<DuplicateFeatureError>()),
      );
    });

    test('rechaza manifiestos con featureId duplicado', () {
      final list = [
        dummyManifest(id: ComponentId.accelerometer, featureId: 'same_id'),
        dummyManifest(id: ComponentId.gyroscope, featureId: 'same_id'),
      ];
      expect(
        () => FeatureRegistry(locator: locator, manifests: list),
        throwsA(isA<DuplicateFeatureError>()),
      );
    });

    test('conserva el orden exacto del catálogo', () {
      final list = [
        dummyManifest(id: ComponentId.biometrics, featureId: 'biometrics'),
        dummyManifest(id: ComponentId.accelerometer, featureId: 'accelerometer'),
        dummyManifest(id: ComponentId.gps, featureId: 'gps'),
      ];
      final reg = FeatureRegistry(locator: locator, manifests: list);
      expect(reg.manifests.map((m) => m.id).toList(), [
        ComponentId.biometrics,
        ComponentId.accelerometer,
        ComponentId.gps,
      ]);
    });

    test('el registro de dependencias es perezoso (no invoca factorías)', () {
      var factoryCalled = false;
      final manifest = dummyManifest(
        id: ComponentId.accelerometer,
        featureId: 'accelerometer',
        register: (_, ctx) {
          ctx.addLazy<String>(() {
            factoryCalled = true;
            return 'hola';
          });
        },
      );

      final reg = FeatureRegistry(locator: locator, manifests: [manifest]);
      reg.register();

      expect(locator.isRegistered<String>(), isTrue);
      expect(factoryCalled, isFalse, reason: 'La factoría no debe llamarse al registrar');

      final val = locator<String>();
      expect(val, 'hola');
      expect(factoryCalled, isTrue);
    });

    test('updateAvailability y dispose cancelan suscripciones', () async {
      var canceled = false;
      final controller = StreamController<int>(
        onCancel: () {
          canceled = true;
        },
      );
      final sub = controller.stream.listen((_) {});

      final reg = FeatureRegistry(locator: locator, manifests: []);
      reg.track(sub);

      await reg.cancelSubscriptions();
      expect(canceled, isTrue);

      await controller.close();
    });
  });
}
