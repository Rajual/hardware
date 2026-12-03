#include "connectivity_probe_windows.h"

flutter::EncodableMap ProbeConnectivityWindows() {
  flutter::EncodableMap m;
  m[flutter::EncodableValue("outcome")] = flutter::EncodableValue("ok");
  m[flutter::EncodableValue("hardwareInfo")] = flutter::EncodableValue("Win32 Network");
  return m;
}
