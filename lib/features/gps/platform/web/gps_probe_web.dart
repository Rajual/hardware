import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

@JS('navigator')
external JSObject get _navigator;

HardwareProbeDetail probeGpsWeb() {
  final hasGeo = _navigator.has('geolocation');
  return HardwareProbeDetail(
    outcome: hasGeo ? ProbeOutcome.ok : ProbeOutcome.noHardware,
    hardwareInfo: hasGeo ? 'Geolocation Web API' : null,
    reason: hasGeo ? null : 'Este navegador no expone navigator.geolocation.',
  );
}
