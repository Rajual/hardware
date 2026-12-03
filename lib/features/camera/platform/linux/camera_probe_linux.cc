#include "camera_probe_linux.h"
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

FlValue* ProbeCameraLinux() {
  const bool has_cam = HasEntries("/sys/class/video4linux");
  FlValue* map = fl_value_new_map();
  fl_value_set_string_take(map, "outcome",
      fl_value_new_string(has_cam ? "ok" : "noHardware"));
  if (has_cam) {
    fl_value_set_string_take(map, "hardwareInfo", fl_value_new_string("V4L2 video4linux"));
  } else {
    fl_value_set_string_take(map, "reason",
        fl_value_new_string("No se detectó cámara V4L2."));
  }
  return map;
}
