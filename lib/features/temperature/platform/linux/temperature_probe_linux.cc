#include "temperature_probe_linux.h"
#include <unistd.h>

FlValue* ProbeTemperatureLinux() {
  const bool has_zone = access("/sys/class/thermal/thermal_zone0/temp", R_OK) == 0;
  FlValue* map = fl_value_new_map();
  fl_value_set_string_take(map, "outcome", fl_value_new_string("ok"));
  fl_value_set_string_take(map, "hardwareInfo",
      fl_value_new_string(has_zone ? "sysfs thermal_zone + FFI" : "FFI Linux"));
  return map;
}
