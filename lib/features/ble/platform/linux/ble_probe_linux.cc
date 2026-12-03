#include "ble_probe_linux.h"
#include <dirent.h>

namespace {
bool HasEntries(const char* path) {
  DIR* dir = opendir(path);
  if (!dir) return false;
  bool found = false;
  while (struct dirent* e = readdir(dir)) {
    if (e->d_name[0] != '.') { found = true; break; }
  }
  closedir(dir);
  return found;
}
}  // namespace

FlValue* ProbeBleLinux() {
  const bool has_bt = HasEntries("/sys/class/bluetooth");
  FlValue* map = fl_value_new_map();
  fl_value_set_string_take(map, "outcome",
      fl_value_new_string(has_bt ? "ok" : "noHardware"));
  if (has_bt) {
    fl_value_set_string_take(map, "hardwareInfo", fl_value_new_string("BlueZ HCI"));
  } else {
    fl_value_set_string_take(map, "reason",
        fl_value_new_string("No se detectó adaptador Bluetooth."));
  }
  return map;
}
