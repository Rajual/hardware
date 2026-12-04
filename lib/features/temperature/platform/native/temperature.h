#ifndef TEMPERATURE_H_
#define TEMPERATURE_H_

#ifdef _WIN32
#define TEMP_EXPORT __declspec(dllexport)
#else
#define TEMP_EXPORT __attribute__((visibility("default"))) __attribute__((used))
#endif

TEMP_EXPORT double read_device_temperature_celsius(void);
TEMP_EXPORT int read_android_thermal_status_ndk(void);

#endif  // TEMPERATURE_H_
