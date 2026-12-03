#include "storage_probe_windows.h"

flutter::EncodableMap ProbeStorageWindows() {
  flutter::EncodableMap m;
  m[flutter::EncodableValue("outcome")] = flutter::EncodableValue("ok");
  m[flutter::EncodableValue("hardwareInfo")] = flutter::EncodableValue("Win32 FileSystem");
  return m;
}
