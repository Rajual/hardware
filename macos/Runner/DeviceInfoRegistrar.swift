import Cocoa
import FlutterMacOS

private final class MacPigeonReaderWriter: FlutterStandardReaderWriter {
  override func writer(with data: NSMutableData) -> FlutterStandardWriter {
    return MacPigeonWriter(data: data)
  }
}

private final class MacPigeonWriter: FlutterStandardWriter {
  override func writeValue(_ value: Any) {
    if let list = value as? [Any?], list.count == 3,
       list[0] is String, list[1] is String, list[2] is String {
      writeByte(129)
      super.writeValue(list)
    } else {
      super.writeValue(value)
    }
  }
}

enum DeviceInfoRegistrar {
  static func register(controller: FlutterViewController) {
    let codec = FlutterStandardMessageCodec(readerWriter: MacPigeonReaderWriter())
    let channel = FlutterBasicMessageChannel(
      name: "dev.flutter.pigeon.hardware.DeviceInfoApi.getDeviceInfo",
      binaryMessenger: controller.engine.binaryMessenger,
      codec: codec
    )
    channel.setMessageHandler { _, reply in
      let os = ProcessInfo.processInfo.operatingSystemVersionString
      reply([[Host.current().localizedName ?? "Mac", "macOS \(os)", "Apple"]])
    }
  }
}
