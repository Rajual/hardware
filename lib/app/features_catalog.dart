import 'package:get_it/get_it.dart';
import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/foundation/feature_manifest.dart';
import 'package:hardware/core/foundation/theory_topic.dart';
import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/permission_gateway.dart';

import '../features/accelerometer/accelerometer_feature.dart';
import '../features/audio/audio_feature.dart';
import '../features/barometer/barometer_feature.dart';
import '../features/battery/battery_feature.dart';
import '../features/biometrics/biometrics_feature.dart';
import '../features/ble/ble_feature.dart';
import '../features/camera/camera_feature.dart';
import '../features/connectivity/connectivity_feature.dart';
import '../features/ffi/ffi_feature.dart';
import '../features/gps/gps_feature.dart';
import '../features/gyroscope/gyroscope_feature.dart';
import '../features/haptics/haptics_feature.dart';
import '../features/input_peripherals/input_peripherals_feature.dart';
import '../features/light_sensor/light_sensor_feature.dart';
import '../features/magnetometer/magnetometer_feature.dart';
import '../features/multi_touch/multi_touch_feature.dart';
import '../features/nfc/nfc_feature.dart';
import '../features/platform_channels/platform_channels_feature.dart';
import '../features/platform_views/platform_views_feature.dart';
import '../features/proximity/proximity_feature.dart';
import '../features/storage/storage_feature.dart';
import '../features/temperature/temperature_feature.dart';

/// Catálogo central de features de la aplicación.
///
/// Este es el ÚNICO archivo fuera de `lib/features/` autorizado para importar
/// los manifiestos de los features. El orden de esta lista determina el orden
/// de las tarjetas en el menú principal y la inicialización.
final List<FeatureManifest> featuresCatalog = <FeatureManifest>[
  biometricsFeature,
  accelerometerFeature,
  gpsFeature,
  cameraFeature,
  gyroscopeFeature,
  magnetometerFeature,
  barometerFeature,
  connectivityFeature,
  bleFeature,
  nfcFeature,
  audioFeature,
  hapticsFeature,
  lightSensorFeature,
  proximityFeature,
  multiTouchFeature,
  batteryFeature,
  storageFeature,
  inputPeripheralsFeature,
  platformChannelsFeature,
  ffiFeature,
  platformViewsFeature,
  temperatureFeature,
];

/// Registra las dependencias de todos los features del catálogo en [locator].
void registerCatalogDependencies(
  GetIt locator,
  FeatureRegistrationContext context,
) {
  for (final manifest in featuresCatalog) {
    manifest.registerDependencies(locator, context);
  }
}

/// Construye el mapa de sondas específicas declaradas en los manifiestos.
Map<ComponentId, Future<HardwareProbeDetail> Function()>
buildCatalogDetailProbes(GetIt locator) => {
  for (final manifest in featuresCatalog)
    if (manifest.probe != null) manifest.id: () => manifest.probe!(locator),
};

/// Todos los temas teóricos declarados por los 21 features del catálogo.
List<TheoryTopic> get catalogTheoryTopics => [
  for (final manifest in featuresCatalog) ...manifest.theoryTopics,
];

/// Tema teórico principal asociado a la demo [id] desde su manifiesto de feature.
TheoryTopic topicForDemo(ComponentId id) {
  for (final manifest in featuresCatalog) {
    if (manifest.id == id && manifest.theoryTopics.isNotEmpty) {
      return manifest.theoryTopics.first;
    }
  }
  return catalogTheoryTopics.first;
}

/// Todos los fragmentos de código auditados declarados por los 21 features.
List<CodeInsight> get catalogCodeInsights => [
  for (final manifest in featuresCatalog) ...manifest.codeInsights,
];

/// Fragmento de código principal asociado a la demo [id].
CodeInsight? codeInsightFor(ComponentId id) {
  for (final manifest in featuresCatalog) {
    if (manifest.id == id && manifest.codeInsights.isNotEmpty) {
      return manifest.codeInsights.first;
    }
  }
  return null;
}

/// Matriz de disponibilidad construida desde los manifiestos de cada feature.
Map<ComponentId, Map<AppPlatform, Availability>>
get catalogAvailabilityMatrix => {
  for (final manifest in featuresCatalog) manifest.id: manifest.availability,
};

/// Permiso principal requerido por cada feature para mostrarse en el menú.
Map<ComponentId, AppPermission> get catalogHomePermissions => {
  for (final manifest in featuresCatalog)
    if (manifest.permissions.isNotEmpty)
      manifest.id: manifest.permissions.first.permission,
};
