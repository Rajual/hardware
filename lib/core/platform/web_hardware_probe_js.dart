import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:hardware/core/foundation/component_id.dart';
import 'package:hardware/core/platform/availability.dart';

import 'device_hardware_probe.dart';

@JS('navigator')
external JSObject get _navigator;

bool _hasProp(JSObject obj, String prop) => obj.has(prop);

/// Sonda de capacidades reales del navegador en Web sin solicitar permisos.
class WebDeviceHardwareProbe implements DeviceHardwareProbe {
  const WebDeviceHardwareProbe({
    this.probes = const <ComponentId, HardwareProbeDetail Function()>{},
  });

  final Map<ComponentId, HardwareProbeDetail Function()> probes;

  @override
  Future<Map<ComponentId, HardwareProbeDetail>> probeAll() async {
    if (probes.isNotEmpty) {
      return {
        for (final entry in probes.entries) entry.key: entry.value(),
      };
    }
    final nav = _navigator;
    final hasGeo = _hasProp(nav, 'geolocation');
    final hasMedia = _hasProp(nav, 'mediaDevices');
    final hasBattery = _hasProp(nav, 'getBattery');
    final online = nav.getProperty<JSBoolean?>('onLine'.toJS)?.toDart ?? true;

    return {
      ComponentId.gps: HardwareProbeDetail(
        outcome: hasGeo ? ProbeOutcome.ok : ProbeOutcome.noHardware,
        hardwareInfo: hasGeo ? 'Geolocation Web API' : null,
        reason: hasGeo ? null : 'Este navegador no expone navigator.geolocation.',
      ),
      ComponentId.camera: HardwareProbeDetail(
        outcome: hasMedia ? ProbeOutcome.ok : ProbeOutcome.noHardware,
        hardwareInfo: hasMedia ? 'MediaDevices Web API' : null,
        reason: hasMedia ? null : 'MediaDevices API no disponible en este navegador.',
      ),
      ComponentId.audio: HardwareProbeDetail(
        outcome: hasMedia ? ProbeOutcome.ok : ProbeOutcome.noHardware,
        hardwareInfo: hasMedia ? 'Web Audio / MediaDevices' : null,
      ),
      ComponentId.battery: HardwareProbeDetail(
        outcome: hasBattery ? ProbeOutcome.ok : ProbeOutcome.ok,
        hardwareInfo: hasBattery ? 'Battery Status Web API' : 'Estimación del navegador',
      ),
      ComponentId.connectivity: HardwareProbeDetail(
        outcome: ProbeOutcome.ok,
        hardwareInfo: online ? 'Navegador en línea' : 'Sin conexión de red',
      ),
      ComponentId.platformChannels: const HardwareProbeDetail(
        outcome: ProbeOutcome.ok,
        hardwareInfo: 'Web Navigator Bridge',
      ),
      ComponentId.platformViews: const HardwareProbeDetail(
        outcome: ProbeOutcome.ok,
        hardwareInfo: 'DOM HtmlElementView',
      ),
      ComponentId.storage: const HardwareProbeDetail(
        outcome: ProbeOutcome.ok,
        hardwareInfo: 'Web localStorage',
      ),
    };
  }
}

DeviceHardwareProbe createDefaultDeviceProbe() =>
    const WebDeviceHardwareProbe();
