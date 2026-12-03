#include "battery_probe_windows.h"
#include <windows.h>

flutter::EncodableMap ProbeBatteryWindows() {
  SYSTEM_POWER_STATUS sps{};
  const bool has_battery = GetSystemPowerStatus(&sps) && sps.BatteryFlag != 128;
  flutter::EncodableMap m;
  m[flutter::EncodableValue("outcome")] = flutter::EncodableValue("ok");
  m[flutter::EncodableValue("hardwareInfo")] =
      flutter::EncodableValue(has_battery ? "Win32 Power Status" : "AC Desktop");
  return m;
}
