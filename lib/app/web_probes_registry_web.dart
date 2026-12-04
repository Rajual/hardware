import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';
import 'package:hardware/core/platform/web_hardware_probe_js.dart';
import 'package:hardware/features/audio/platform/web/audio_probe_web.dart';
import 'package:hardware/features/battery/platform/web/battery_probe_web.dart';
import 'package:hardware/features/camera/platform/web/camera_probe_web.dart';
import 'package:hardware/features/connectivity/platform/web/connectivity_probe_web.dart';
import 'package:hardware/features/gps/platform/web/gps_probe_web.dart';
import 'package:hardware/features/platform_channels/platform/web/platform_channels_probe_web.dart';
import 'package:hardware/features/platform_views/platform/web/platform_views_probe_web.dart';
import 'package:hardware/features/storage/platform/web/storage_probe_web.dart';
import 'package:hardware/features/temperature/platform/web/temperature_probe_web.dart';

typedef WebProbeFn = HardwareProbeDetail Function();

/// Registra las sondas Web modulares declaradas dentro de cada feature.
DeviceHardwareProbe createAppDeviceProbe() => const WebDeviceHardwareProbe(
  probes: <ComponentId, WebProbeFn>{
    ComponentId.gps: probeGpsWeb,
    ComponentId.camera: probeCameraWeb,
    ComponentId.audio: probeAudioWeb,
    ComponentId.battery: probeBatteryWeb,
    ComponentId.connectivity: probeConnectivityWeb,
    ComponentId.platformChannels: probePlatformChannelsWeb,
    ComponentId.platformViews: probePlatformViewsWeb,
    ComponentId.storage: probeStorageWeb,
    ComponentId.temperature: probeTemperatureWeb,
  },
);
