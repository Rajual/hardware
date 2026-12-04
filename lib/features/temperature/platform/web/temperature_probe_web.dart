import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

@JS('window')
external JSObject get _window;

HardwareProbeDetail probeTemperatureWeb() {
  final hasPressure = _window.has('PressureObserver');
  return HardwareProbeDetail(
    outcome: ProbeOutcome.ok,
    hardwareInfo: hasPressure
        ? 'W3C Compute Pressure API'
        : 'Contexto Web (sin sensor térmico)',
  );
}
