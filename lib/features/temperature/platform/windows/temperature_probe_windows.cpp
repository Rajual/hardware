#include "temperature_probe_windows.h"

flutter::EncodableMap ProbeTemperatureWindows() {
  flutter::EncodableMap m;
  m[flutter::EncodableValue("outcome")] = flutter::EncodableValue("ok");
  m[flutter::EncodableValue("hardwareInfo")] = flutter::EncodableValue("Win32 Thermal / FFI");
  return m;
}
