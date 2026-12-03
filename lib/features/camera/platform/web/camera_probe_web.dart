import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

@JS('navigator')
external JSObject get _navigator;

HardwareProbeDetail probeCameraWeb() {
  final hasMedia = _navigator.has('mediaDevices');
  return HardwareProbeDetail(
    outcome: hasMedia ? ProbeOutcome.ok : ProbeOutcome.noHardware,
    hardwareInfo: hasMedia ? 'MediaDevices Web API' : null,
    reason: hasMedia ? null : 'MediaDevices API no disponible en este navegador.',
  );
}
