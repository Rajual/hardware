#include "platform_channels_linux.h"

#include <sys/utsname.h>

#include <fstream>
#include <string>

namespace {

std::string ReadOsPrettyName() {
  std::ifstream file("/etc/os-release");
  std::string line;
  while (std::getline(file, line)) {
    const std::string prefix = "PRETTY_NAME=";
    if (line.rfind(prefix, 0) == 0) {
      std::string val = line.substr(prefix.size());
      if (val.size() >= 2 && val.front() == '"' && val.back() == '"') {
        val = val.substr(1, val.size() - 2);
      }
      return val;
    }
  }
  return "Linux";
}

// Codec compatible con Pigeon v26 (tag 129 para DeviceInfoDto).
struct _FlPigeonDeviceCodec {
  FlStandardMessageCodec parent_instance;
};

G_DECLARE_FINAL_TYPE(FlPigeonDeviceCodec,
                     fl_pigeon_device_codec,
                     FL,
                     PIGEON_DEVICE_CODEC,
                     FlStandardMessageCodec)

G_DEFINE_TYPE(FlPigeonDeviceCodec,
              fl_pigeon_device_codec,
              fl_standard_message_codec_get_type())

static gboolean fl_pigeon_device_codec_write_value(
    FlStandardMessageCodec* codec,
    GByteArray* buffer,
    FlValue* value,
    GError** error) {
  if (fl_value_get_type(value) == FL_VALUE_TYPE_CUSTOM &&
      fl_value_get_custom_type(value) == 129) {
    const guint8 tag = 129;
    g_byte_array_append(buffer, &tag, 1);
    FlValue* list = const_cast<FlValue*>(
        static_cast<const FlValue*>(fl_value_get_custom_value(value)));
    return fl_standard_message_codec_write_value(codec, buffer, list, error);
  }
  return FL_STANDARD_MESSAGE_CODEC_CLASS(fl_pigeon_device_codec_parent_class)
      ->write_value(codec, buffer, value, error);
}

static void fl_pigeon_device_codec_class_init(
    FlPigeonDeviceCodecClass* klass) {
  FL_STANDARD_MESSAGE_CODEC_CLASS(klass)->write_value =
      fl_pigeon_device_codec_write_value;
}

static void fl_pigeon_device_codec_init(FlPigeonDeviceCodec* self) {}

static void device_info_message_cb(FlBasicMessageChannel* channel,
                                   FlValue* message,
                                   FlBasicMessageChannelResponseHandle* handle,
                                   gpointer user_data) {
  struct utsname uts {};
  uname(&uts);
  std::string model =
      std::string(uts.sysname) + " " + std::string(uts.machine);
  std::string os_ver = ReadOsPrettyName();

  g_autoptr(FlValue) fields = fl_value_new_list();
  fl_value_append_take(fields, fl_value_new_string(model.c_str()));
  fl_value_append_take(fields, fl_value_new_string(os_ver.c_str()));
  fl_value_append_take(fields, fl_value_new_string("Linux"));

  g_autoptr(FlValue) dto = fl_value_new_custom_object(
      129, fl_value_ref(fields),
      reinterpret_cast<GDestroyNotify>(fl_value_unref));

  g_autoptr(FlValue) reply = fl_value_new_list();
  fl_value_append(reply, dto);

  fl_basic_message_channel_respond(channel, handle, reply, nullptr);
}

struct TickerState {
  FlEventChannel* channel;
  guint source_id;
  int64_t count;
};

static gboolean ticker_tick_cb(gpointer user_data) {
  auto* state = static_cast<TickerState*>(user_data);
  state->count += 1;
  g_autoptr(FlValue) val = fl_value_new_int(state->count);
  fl_event_channel_send(state->channel, val, nullptr, nullptr);
  return G_SOURCE_CONTINUE;
}

static FlMethodErrorResponse* ticker_listen_cb(FlEventChannel* channel,
                                               FlValue* args,
                                               gpointer user_data) {
  auto* state = static_cast<TickerState*>(user_data);
  state->count = 0;
  if (state->source_id == 0) {
    state->source_id = g_timeout_add_seconds(1, ticker_tick_cb, state);
  }
  return nullptr;
}

static FlMethodErrorResponse* ticker_cancel_cb(FlEventChannel* channel,
                                               FlValue* args,
                                               gpointer user_data) {
  auto* state = static_cast<TickerState*>(user_data);
  if (state->source_id != 0) {
    g_source_remove(state->source_id);
    state->source_id = 0;
  }
  return nullptr;
}

static void ticker_state_free(gpointer data) {
  auto* state = static_cast<TickerState*>(data);
  if (state->source_id != 0) {
    g_source_remove(state->source_id);
  }
  delete state;
}

}  // namespace

void register_platform_channels_linux(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) registrar =
      fl_plugin_registry_get_registrar_for_plugin(
          registry, "PlatformChannelsLinux");
  FlBinaryMessenger* messenger = fl_plugin_registrar_get_messenger(registrar);

  g_autoptr(FlPigeonDeviceCodec) pigeon_codec = FL_PIGEON_DEVICE_CODEC(
      g_object_new(fl_pigeon_device_codec_get_type(), nullptr));
  FlBasicMessageChannel* device_channel = fl_basic_message_channel_new(
      messenger, "dev.flutter.pigeon.hardware.DeviceInfoApi.getDeviceInfo",
      FL_MESSAGE_CODEC(pigeon_codec));
  fl_basic_message_channel_set_message_handler(
      device_channel, device_info_message_cb, nullptr, nullptr);

  g_autoptr(FlStandardMethodCodec) std_codec = fl_standard_method_codec_new();
  FlEventChannel* ticker_channel = fl_event_channel_new(
      messenger, "hardware/ticker", FL_METHOD_CODEC(std_codec));
  auto* ticker_state = new TickerState{ticker_channel, 0, 0};
  fl_event_channel_set_stream_handlers(
      ticker_channel, ticker_listen_cb, ticker_cancel_cb, ticker_state,
      ticker_state_free);
}
