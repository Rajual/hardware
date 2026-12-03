import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

HardwareProbeDetail probePlatformViewsWeb() => const HardwareProbeDetail(
  outcome: ProbeOutcome.ok,
  hardwareInfo: 'DOM HtmlElementView',
);
