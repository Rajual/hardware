#include "hardware_probes.h"

#include "../../lib/features/battery/platform/linux/battery_probe_linux.h"
#include "../../lib/features/ble/platform/linux/ble_probe_linux.h"
#include "../../lib/features/camera/platform/linux/camera_probe_linux.h"
#include "../../lib/features/connectivity/platform/linux/connectivity_probe_linux.h"
#include "../../lib/features/platform_channels/platform/linux/platform_channels_probe_linux.h"
#include "../../lib/features/storage/platform/linux/storage_probe_linux.h"
#include "../../lib/features/temperature/platform/linux/temperature_probe_linux.h"

namespace {

static void probe_method_call_cb(FlMethodChannel* channel,
                                 FlMethodCall* method_call,
                                 gpointer user_data) {
  if (g_strcmp0(fl_method_call_get_name(method_call), "probeAll") != 0) {
    fl_method_call_respond_not_implemented(method_call, nullptr);
    return;
  }

  g_autoptr(FlValue) result = fl_value_new_map();
  fl_value_set_string_take(result, "battery", ProbeBatteryLinux());
  fl_value_set_string_take(result, "ble", ProbeBleLinux());
  fl_value_set_string_take(result, "camera", ProbeCameraLinux());
  fl_value_set_string_take(result, "connectivity", ProbeConnectivityLinux());
  fl_value_set_string_take(result, "storage", ProbeStorageLinux());
  fl_value_set_string_take(
      result, "platformChannels", ProbePlatformChannelsLinux());
  fl_value_set_string_take(result, "temperature", ProbeTemperatureLinux());

  fl_method_call_respond_success(method_call, result, nullptr);
}

}  // namespace

void register_linux_hardware_probes(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "HardwareProbes");
  FlBinaryMessenger* messenger = fl_plugin_registrar_get_messenger(registrar);

  g_autoptr(FlStandardMethodCodec) std_codec = fl_standard_method_codec_new();
  FlMethodChannel* probe_channel = fl_method_channel_new(
      messenger, "hardware/probes", FL_METHOD_CODEC(std_codec));
  fl_method_channel_set_method_call_handler(
      probe_channel, probe_method_call_cb, nullptr, nullptr);
}
