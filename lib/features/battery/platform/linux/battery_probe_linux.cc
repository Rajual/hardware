#include "battery_probe_linux.h"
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

FlValue* ProbeBatteryLinux() {
  const bool has_battery = HasEntries("/sys/class/power_supply");
  FlValue* map = fl_value_new_map();
  fl_value_set_string_take(map, "outcome", fl_value_new_string("ok"));
  fl_value_set_string_take(map, "hardwareInfo",
      fl_value_new_string(has_battery ? "sysfs power_supply" : "AC Desktop"));
  return map;
}
