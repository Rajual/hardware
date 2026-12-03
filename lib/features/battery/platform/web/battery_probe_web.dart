import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

@JS('navigator')
external JSObject get _navigator;

HardwareProbeDetail probeBatteryWeb() {
  final hasBattery = _navigator.has('getBattery');
  return HardwareProbeDetail(
    outcome: ProbeOutcome.ok,
    hardwareInfo: hasBattery ? 'Battery Status Web API' : 'Estimación del navegador',
  );
}
