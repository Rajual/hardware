import 'package:hardware/core/platform/availability.dart';
import 'package:hardware/core/platform/device_hardware_probe.dart';

HardwareProbeDetail probePlatformChannelsWeb() => const HardwareProbeDetail(
  outcome: ProbeOutcome.ok,
  hardwareInfo: 'Web Navigator Bridge',
);
