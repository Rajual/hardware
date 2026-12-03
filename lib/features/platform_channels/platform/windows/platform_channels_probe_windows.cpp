#include "platform_channels_probe_windows.h"

flutter::EncodableMap ProbePlatformChannelsWindows() {
  flutter::EncodableMap m;
  m[flutter::EncodableValue("outcome")] = flutter::EncodableValue("ok");
  m[flutter::EncodableValue("hardwareInfo")] = flutter::EncodableValue("Win32 MethodChannel");
  return m;
}
