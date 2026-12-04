#include "temperature.h"

#if defined(__linux__) || defined(__ANDROID__)
#include <stdio.h>

double read_device_temperature_celsius(void) {
  char path[64];
  for (int i = 0; i < 10; ++i) {
    snprintf(path, sizeof(path), "/sys/class/thermal/thermal_zone%d/temp", i);
    FILE* f = fopen(path, "r");
    if (f) {
      long raw = 0;
      if (fscanf(f, "%ld", &raw) == 1 && raw > 0) {
        fclose(f);
        return raw > 1000 ? (double)raw / 1000.0 : (double)raw;
      }
      fclose(f);
    }
  }

  FILE* bat = fopen("/sys/class/power_supply/battery/temp", "r");
  if (bat) {
    long tenths = 0;
    if (fscanf(bat, "%ld", &tenths) == 1 && tenths > 0) {
      fclose(bat);
      return tenths > 1000 ? (double)tenths / 1000.0 : (double)tenths / 10.0;
    }
    fclose(bat);
  }
  return -1.0;
}
#else
double read_device_temperature_celsius(void) {
  return -1.0;
}
#endif

#ifdef __ANDROID__
#include <dlfcn.h>

typedef void* (*AThermalAcquireFn)(void);
typedef int (*AThermalGetStatusFn)(void*);
typedef void (*AThermalReleaseFn)(void*);

int read_android_thermal_status_ndk(void) {
  void* handle = dlopen("libandroid.so", RTLD_LAZY);
  if (!handle) return -1;

  AThermalAcquireFn acquire =
      (AThermalAcquireFn)dlsym(handle, "AThermal_acquireManager");
  AThermalGetStatusFn get_status =
      (AThermalGetStatusFn)dlsym(handle, "AThermal_getCurrentThermalStatus");
  AThermalReleaseFn release =
      (AThermalReleaseFn)dlsym(handle, "AThermal_releaseManager");

  if (!acquire || !get_status) {
    dlclose(handle);
    return -1;
  }

  void* mgr = acquire();
  if (!mgr) {
    dlclose(handle);
    return -1;
  }

  int status = get_status(mgr);
  if (release) release(mgr);
  dlclose(handle);
  return status;
}
#else
int read_android_thermal_status_ndk(void) {
  return -1;
}
#endif
