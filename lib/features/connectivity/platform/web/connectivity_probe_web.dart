import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

@JS('navigator')
external JSObject get _navigator;

HardwareProbeDetail probeConnectivityWeb() {
  final online = _navigator.getProperty<JSBoolean?>('onLine'.toJS)?.toDart ?? true;
  return HardwareProbeDetail(
    outcome: ProbeOutcome.ok,
    hardwareInfo: online ? 'Navegador en línea' : 'Sin conexión de red',
  );
}
