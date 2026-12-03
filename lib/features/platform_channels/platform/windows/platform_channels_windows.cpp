#include "platform_channels_windows.h"

#include <flutter/basic_message_channel.h>
#include <flutter/encodable_value.h>
#include <flutter/event_channel.h>
#include <flutter/event_stream_handler_functions.h>
#include <flutter/standard_message_codec.h>
#include <flutter/standard_method_codec.h>
#include <windows.h>

#include <atomic>
#include <memory>
#include <string>
#include <thread>

namespace {

class PigeonDeviceCodecSerializer : public flutter::StandardCodecSerializer {
 public:
  static const PigeonDeviceCodecSerializer& GetInstance() {
    static PigeonDeviceCodecSerializer instance;
    return instance;
  }

  void WriteValue(const flutter::EncodableValue& value,
                  flutter::ByteStreamWriter* stream) const override {
    if (const auto* custom =
            std::get_if<flutter::CustomEncodableValue>(&value)) {
      if (custom->type() == typeid(flutter::EncodableList)) {
        stream->WriteByte(129);
        WriteValue(flutter::EncodableValue(
                       std::any_cast<flutter::EncodableList>(*custom)),
                   stream);
        return;
      }
    }
    flutter::StandardCodecSerializer::WriteValue(value, stream);
  }
};

}  // namespace

void RegisterPlatformChannelsWindows(flutter::FlutterEngine* engine) {
  auto* messenger = engine->messenger();

  const auto& pigeon_codec = flutter::StandardMessageCodec::GetInstance(
      &PigeonDeviceCodecSerializer::GetInstance());
  auto device_channel =
      std::make_unique<flutter::BasicMessageChannel<flutter::EncodableValue>>(
          messenger,
          "dev.flutter.pigeon.hardware.DeviceInfoApi.getDeviceInfo",
          &pigeon_codec);
  device_channel->SetMessageHandler([](const auto& message, auto reply) {
    SYSTEM_INFO sys_info{};
    GetNativeSystemInfo(&sys_info);
    std::string arch = "x64";
    if (sys_info.wProcessorArchitecture == PROCESSOR_ARCHITECTURE_ARM64) {
      arch = "ARM64";
    }
    flutter::EncodableList fields{
        flutter::EncodableValue("Windows PC (" + arch + ")"),
        flutter::EncodableValue("Windows"),
        flutter::EncodableValue("Microsoft"),
    };
    flutter::EncodableList wrapper;
    wrapper.push_back(
        flutter::EncodableValue(flutter::CustomEncodableValue(fields)));
    reply(flutter::EncodableValue(wrapper));
  });
  device_channel.release();

  auto ticker_channel =
      std::make_unique<flutter::EventChannel<flutter::EncodableValue>>(
          messenger, "hardware/ticker",
          &flutter::StandardMethodCodec::GetInstance());

  auto active = std::make_shared<std::atomic<bool>>(false);
  auto handler = std::make_unique<
      flutter::StreamHandlerFunctions<flutter::EncodableValue>>(
      [active](const flutter::EncodableValue* arguments,
               std::unique_ptr<flutter::EventSink<flutter::EncodableValue>>&&
                   events)
          -> std::unique_ptr<
              flutter::StreamHandlerError<flutter::EncodableValue>> {
        active->store(true);
        std::shared_ptr<flutter::EventSink<flutter::EncodableValue>> sink =
            std::move(events);
        std::thread([active, sink]() {
          int64_t count = 0;
          while (active->load()) {
            std::this_thread::sleep_for(std::chrono::seconds(1));
            if (!active->load()) break;
            count += 1;
            sink->Success(flutter::EncodableValue(count));
          }
        }).detach();
        return nullptr;
      },
      [active](const flutter::EncodableValue* arguments)
          -> std::unique_ptr<
              flutter::StreamHandlerError<flutter::EncodableValue>> {
        active->store(false);
        return nullptr;
      });
  ticker_channel->SetStreamHandler(std::move(handler));
  ticker_channel.release();
}
