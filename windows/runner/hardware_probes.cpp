#include "hardware_probes.h"

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>

#include <memory>

#include "../../lib/features/battery/platform/windows/battery_probe_windows.h"
#include "../../lib/features/connectivity/platform/windows/connectivity_probe_windows.h"
#include "../../lib/features/platform_channels/platform/windows/platform_channels_probe_windows.h"
#include "../../lib/features/storage/platform/windows/storage_probe_windows.h"
#include "../../lib/features/temperature/platform/windows/temperature_probe_windows.h"

void RegisterWindowsHardwareProbes(flutter::FlutterEngine* engine) {
  auto* messenger = engine->messenger();

  auto probe_channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "hardware/probes",
          &flutter::StandardMethodCodec::GetInstance());
  probe_channel->SetMethodCallHandler([](const auto& call, auto result) {
    if (call.method_name() != "probeAll") {
      result->NotImplemented();
      return;
    }
    flutter::EncodableMap map;
    map[flutter::EncodableValue("battery")] =
        flutter::EncodableValue(ProbeBatteryWindows());
    map[flutter::EncodableValue("storage")] =
        flutter::EncodableValue(ProbeStorageWindows());
    map[flutter::EncodableValue("connectivity")] =
        flutter::EncodableValue(ProbeConnectivityWindows());
    map[flutter::EncodableValue("platformChannels")] =
        flutter::EncodableValue(ProbePlatformChannelsWindows());
    map[flutter::EncodableValue("temperature")] =
        flutter::EncodableValue(ProbeTemperatureWindows());
    result->Success(flutter::EncodableValue(map));
  });
  probe_channel.release();
}
