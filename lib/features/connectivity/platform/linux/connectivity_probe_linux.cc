#include "connectivity_probe_linux.h"

FlValue* ProbeConnectivityLinux() {
  FlValue* map = fl_value_new_map();
  fl_value_set_string_take(map, "outcome", fl_value_new_string("ok"));
  fl_value_set_string_take(map, "hardwareInfo",
      fl_value_new_string("NetworkManager / sysfs"));
  return map;
}
